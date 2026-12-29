//
//  CornersDroplet.swift
//  Corners
//

import AppKit
import Combine
@_weakLinked import DroppyKit
import Foundation
import SwiftUI

/// The class Droppy's loader instantiates, named in the bundle's `NSPrincipalClass`.
@objc(CornersPrincipal)
public final class CornersPrincipal: NSObject, DropletPrincipal {
    public override init() { super.init() }

    @MainActor public func makeDroplet() -> AnyObject { CornersDroplet() }
}

/// Corners droplet: rounded display corners for macOS displays.
@MainActor
public final class CornersDroplet: NSObject, ObservableObject, Droplet {
    public nonisolated static let id: DropletID = "corners"
    public static let widgetID: ShelfWidgetID = "corners.main"
    public static let toggleShortcutID = "corners.toggle"
    public static let toggleHUDID = "corners.toggle.hud"

    public let engine = CornersEngine()
    public private(set) var host: DropletHost?
    private var cancellables = Set<AnyCancellable>()

    public override init() {
        super.init()
    }

    public func activate(host: DropletHost) throws {
        cancellables.removeAll()
        self.host = host
        host.log.info("Corners activated")

        engine.settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)

        host.shortcuts.register(
            id: Self.toggleShortcutID,
            title: String(dropletLocalized: "Toggle rounded corners"),
            defaultShortcut: nil
        ) { [weak self] in
            self?.toggleEnabled(showHUD: true)
        }

        engine.start(with: host)
    }

    public func deactivate() {
        cancellables.removeAll()
        host?.shortcuts.unregister(id: Self.toggleShortcutID)
        CornersHUD.dismiss(host: host)
        host?.log.info("Corners deactivating")
        engine.stop()
        host = nil
    }

    public func toggleEnabled(showHUD: Bool = true) {
        engine.settings.isEnabled.toggle()
        let isEnabled = engine.settings.isEnabled
        host?.log.info("Corners \(isEnabled ? "enabled" : "paused")")
        host?.thunderstorm.invalidateResults()

        if showHUD {
            CornersHUD.presentToggle(
                isEnabled: isEnabled,
                radius: engine.settings.radius,
                host: host
            )
        }
    }
}

// MARK: - Shelf widget

extension CornersDroplet: ShelfWidgetCompositionProviding {
    public var widgetDescriptors: [ShelfWidgetDescriptor] {
        [
            ShelfWidgetDescriptor(
                id: Self.widgetID,
                title: String(dropletLocalized: "Corners"),
                systemImage: "display",
                layoutTraits: ShelfWidgetLayoutTraits(
                    single: ShelfWidgetModeSize(width: 420, contentHeight: 124),
                    split: ShelfWidgetModeSize(width: 210, contentHeight: 74),
                    header: .standard
                )
            )
        ]
    }

    public func makeWidgetContent(_ id: ShelfWidgetID, layout: ShelfWidgetLayout) -> AnyView {
        AnyView(CornersWidget(droplet: self, layout: layout))
    }

    public func makeWidgetSettingsPopover(_ id: ShelfWidgetID) -> AnyView? { nil }
}

// MARK: - Settings pane

extension CornersDroplet: SettingsPaneProviding {
    public func makeSettingsPane(context: SettingsPaneContext) -> AnyView {
        let pane = CornersSettingsPane(engine: engine)
        if let defaults = host?.preferences.userDefaults {
            return AnyView(pane.defaultAppStorage(defaults))
        }
        return AnyView(pane)
    }

    public var settingsSearchEntries: [SettingsSearchEntry] {
        [
            SettingsSearchEntry(title: String(dropletLocalized: "Rounded corners"), keywords: ["corners", "screen", "bezel", "display", "squircle"], anchorID: "corners.enabled"),
            SettingsSearchEntry(title: String(dropletLocalized: "Keyboard shortcut"), keywords: ["shortcut", "hotkey", "toggle"], anchorID: "corners.shortcut"),
            SettingsSearchEntry(title: String(dropletLocalized: "Preset"), keywords: ["preset", "macbook", "proled", "air", "crt"], anchorID: "corners.preset"),
            SettingsSearchEntry(title: String(dropletLocalized: "Corner radius"), keywords: ["radius", "pixels", "points", "size", "curve"], anchorID: "corners.radius"),
            SettingsSearchEntry(title: String(dropletLocalized: "Curve style"), keywords: ["squircle", "circular", "g2", "continuous"], anchorID: "corners.style"),
            SettingsSearchEntry(title: String(dropletLocalized: "Corners to round"), keywords: ["bottom", "four", "placement", "notch"], anchorID: "corners.targetCorners"),
            SettingsSearchEntry(title: String(dropletLocalized: "Active displays"), keywords: ["builtin", "external", "monitor", "screens"], anchorID: "corners.targetDisplays"),
            SettingsSearchEntry(title: String(dropletLocalized: "Lock screen and screen saver"), keywords: ["lock", "saver", "loginwindow", "restricted"], anchorID: "corners.lockScreen")
        ]
    }
}

// MARK: - HUD presenting

extension CornersDroplet: HUDPresenting {}
