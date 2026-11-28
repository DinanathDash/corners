//
//  CornersDroplet.swift
//  Corners
//

import AppKit
import Combine
import DroppyKit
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
        engine.settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    public func activate(host: DropletHost) throws {
        self.host = host
        host.log.info("Corners activated")

        host.shortcuts.register(
            id: Self.toggleShortcutID,
            title: "Toggle rounded corners",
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

        if showHUD {
            CornersHUD.presentToggle(
                isEnabled: isEnabled,
                radius: engine.settings.radius,
                host: host,
                droplet: self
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
                title: "Corners",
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
        AnyView(CornersWidget(droplet: self))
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
            SettingsSearchEntry(title: "Rounded corners", keywords: ["corners", "screen", "bezel", "display", "squircle"]),
            SettingsSearchEntry(title: "Corner radius", keywords: ["radius", "pixels", "points", "size", "curve"]),
            SettingsSearchEntry(title: "Preset", keywords: ["preset", "macbook", "proled", "air", "crt"]),
            SettingsSearchEntry(title: "Curve style", keywords: ["squircle", "circular", "g2", "continuous"]),
            SettingsSearchEntry(title: "Corners to round", keywords: ["bottom", "four", "placement", "notch"]),
            SettingsSearchEntry(title: "Active displays", keywords: ["builtin", "external", "monitor", "screens"]),
            SettingsSearchEntry(title: "Keyboard shortcut", keywords: ["shortcut", "hotkey", "toggle"])
        ]
    }
}


// MARK: - HUD presenting

extension CornersDroplet: HUDPresenting {}
