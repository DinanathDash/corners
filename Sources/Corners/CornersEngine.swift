//
//  CornersEngine.swift
//  Corners
//

import AppKit
import Combine
@_weakLinked import DroppyKit
import Foundation

@MainActor
public final class CornersEngine: ObservableObject {
    public var settings: CornersSettings
    public private(set) var host: DropletHost?
    private var cancellables = Set<AnyCancellable>()

    private struct WindowKey: Hashable {
        let displayID: CGDirectDisplayID
        let corner: CornerPosition
    }

    private var activeWindows: [WindowKey: CornerOverlayWindow] = [:]
    private var pendingRefresh: DispatchWorkItem?
    private var pendingReorder = false
    private var isRunning = false

    @Published public private(set) var shortcutLabel: String = String(dropletLocalized: "Set up")

    public convenience init() {
        self.init(settings: CornersSettings())
    }

    public init(settings: CornersSettings) {
        self.settings = settings
    }

    public func refreshShortcutLabel() {
        let next: String
        if let shortcut = host?.shortcuts.currentShortcut(id: CornersDroplet.toggleShortcutID) ?? settings.toggleShortcut {
            next = shortcut.displayString
        } else {
            next = String(dropletLocalized: "Set up")
        }
        if shortcutLabel != next {
            shortcutLabel = next
        }
    }

    public func start(with host: DropletHost) {
        stop()
        self.host = host
        self.isRunning = true
        settings.setHost(host)
        refreshShortcutLabel()

        let nc = NotificationCenter.default
        let wsNc = NSWorkspace.shared.notificationCenter

        // Display configuration / resolution changes
        nc.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.scheduleRefresh(reorder: true)
            }
            .store(in: &cancellables)

        // Screen wake / session become active
        wsNc.publisher(for: NSWorkspace.screensDidWakeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.scheduleRefresh(reorder: true)
            }
            .store(in: &cancellables)

        wsNc.publisher(for: NSWorkspace.sessionDidBecomeActiveNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.scheduleRefresh(reorder: true)
            }
            .store(in: &cancellables)

        // Lock screen and screensaver transitions
        let dnc = DistributedNotificationCenter.default()
        let lockScreenNotifications: [Notification.Name] = [
            Notification.Name("com.apple.screenIsLocked"),
            Notification.Name("com.apple.screensaver.didstart")
        ]

        for name in lockScreenNotifications {
            dnc.publisher(for: name)
                .receive(on: RunLoop.main)
                .sink { [weak self] _ in
                    guard let self, self.isRunning, self.settings.isEnabled else { return }
                    for window in self.activeWindows.values {
                        window.orderFrontRegardless()
                        TopWindowElevator.shared.elevate(window: window)
                    }
                }
                .store(in: &cancellables)
        }

        // Settings updates (coalesced so preset changes refresh once)
        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
                self?.scheduleRefresh(reorder: false)
            }
            .store(in: &cancellables)

        refreshWindows(reorder: true)
    }

    public func stop() {
        isRunning = false
        pendingReorder = false
        pendingRefresh?.cancel()
        pendingRefresh = nil
        cancellables.removeAll()
        tearDownAllWindows()
        settings.clearHost()
        host = nil
    }

    private func scheduleRefresh(reorder: Bool) {
        guard isRunning else { return }
        pendingReorder = pendingReorder || reorder
        pendingRefresh?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isRunning else { return }
            let shouldReorder = self.pendingReorder
            self.pendingReorder = false
            self.pendingRefresh = nil
            self.refreshWindows(reorder: shouldReorder)
        }
        pendingRefresh = work
        DispatchQueue.main.async(execute: work)
    }

    public func refreshWindows(reorder: Bool = false) {
        guard isRunning, settings.isEnabled else {
            tearDownAllWindows()
            return
        }

        let screens = NSScreen.screens
        guard !screens.isEmpty else {
            tearDownAllWindows()
            return
        }

        var desiredKeys = Set<WindowKey>()

        for screen in screens {
            let f = screen.frame
            guard f.width > 0, f.height > 0, !f.origin.x.isNaN, !f.origin.y.isNaN else { continue }

            let displayID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID ?? 0
            guard isDisplayEligible(displayID: displayID) else { continue }

            let corners = eligibleCorners(for: displayID)
            for corner in corners {
                let key = WindowKey(displayID: displayID, corner: corner)
                desiredKeys.insert(key)

                if let window = activeWindows[key] {
                    window.update(screen: screen, radius: settings.radius, style: settings.style)
                    if reorder {
                        window.orderFrontRegardless()
                        TopWindowElevator.shared.elevate(window: window)
                    }
                } else {
                    let window = CornerOverlayWindow(
                        corner: corner,
                        screen: screen,
                        radius: settings.radius,
                        style: settings.style
                    )
                    window.orderFrontRegardless()
                    activeWindows[key] = window
                }
            }
        }

        // Clean up windows that are no longer eligible
        for (key, window) in activeWindows where !desiredKeys.contains(key) {
            window.tearDown()
            activeWindows.removeValue(forKey: key)
        }
    }

    private func isDisplayEligible(displayID: CGDirectDisplayID) -> Bool {
        let isBuiltin = CGDisplayIsBuiltin(displayID) != 0
        switch settings.targetDisplays {
        case .allDisplays:
            return true
        case .builtInOnly:
            return isBuiltin
        case .externalOnly:
            return !isBuiltin
        }
    }

    private func eligibleCorners(for displayID: CGDirectDisplayID) -> [CornerPosition] {
        switch settings.targetCorners {
        case .bottomOnly:
            return [.bottomLeft, .bottomRight]
        case .allFour:
            return [.bottomLeft, .bottomRight, .topLeft, .topRight]
        }
    }

    private func tearDownAllWindows() {
        for (_, window) in activeWindows {
            window.tearDown()
        }
        activeWindows.removeAll()
    }
}
