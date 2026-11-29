//
//  CornersEngine.swift
//  Corners
//

import AppKit
import Combine
import DroppyKit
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

    public var shortcutLabel: String {
        if let shortcut = host?.shortcuts.currentShortcut(id: CornersDroplet.toggleShortcutID) ?? settings.toggleShortcut {
            return shortcut.displayString
        }
        return "Set up"
    }

    public init(settings: CornersSettings = CornersSettings()) {
        self.settings = settings
    }

    public func start(with host: DropletHost) {
        self.host = host
        settings.setHost(host)

        let nc = NotificationCenter.default
        let wsNc = NSWorkspace.shared.notificationCenter

        // Display configuration / resolution changes
        nc.publisher(for: NSApplication.didChangeScreenParametersNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshWindows()
            }
            .store(in: &cancellables)

        // Screen wake / session become active
        wsNc.publisher(for: NSWorkspace.screensDidWakeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshWindows()
            }
            .store(in: &cancellables)

        wsNc.publisher(for: NSWorkspace.sessionDidBecomeActiveNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshWindows()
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
                    guard let self, self.settings.isEnabled else { return }
                    for window in self.activeWindows.values {
                        window.orderFrontRegardless()
                        TopWindowElevator.shared.elevate(window: window)
                    }
                }
                .store(in: &cancellables)
        }

        // Settings updates
        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
                DispatchQueue.main.async {
                    self?.refreshWindows()
                }
            }
            .store(in: &cancellables)

        refreshWindows()
    }

    public func stop() {
        cancellables.removeAll()
        tearDownAllWindows()
        host = nil
    }

    public func refreshWindows() {
        guard settings.isEnabled else {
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
                    window.orderFrontRegardless()
                    TopWindowElevator.shared.elevate(window: window)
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
