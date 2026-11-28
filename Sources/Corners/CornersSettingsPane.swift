//
//  CornersSettingsPane.swift
//  Corners
//

import AppKit
import DroppyKit
import SwiftUI

public struct CornersSettingsPane: View {
    @ObservedObject var engine: CornersEngine
    @ObservedObject var settings: CornersSettings

    public init(engine: CornersEngine) {
        self.engine = engine
        self.settings = engine.settings
    }

    public var body: some View {
        DropletSettingsPane {
            generalSection
            placementAndCurvatureSection
        }
        .onAppear {
            engine.objectWillChange.send()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            engine.objectWillChange.send()
        }
    }

    // MARK: - General section

    private var generalSection: some View {
        DropletSettingsSection {
            settingsSectionHeader("General")
        } content: {
            DropletSettingsCard {
                DropletToggleRow(
                    title: "Rounded corners",
                    icon: "display",
                    subtitle: "Overlays smooth rounded corners on your Mac's screen.",
                    isOn: $settings.isEnabled
                )

                DropletControlRow(
                    title: "Keyboard shortcut",
                    infoTip: "Set or change the shortcut on Droppy's Shortcuts page."
                ) {
                    Button(engine.shortcutLabel) {
                        _ = engine.host?.workspace.openShortcuts()
                    }
                    .buttonStyle(.bordered)
                    .help("Set on Droppy's Shortcuts page")
                }

                DropletGroupedPickerRow(
                    title: "Preset",
                    icon: "macbook",
                    subtitle: "Hardware-matched curves for popular Apple displays"
                ) {
                    Picker("Preset", selection: $settings.preset) {
                        ForEach(CornerPreset.allCases) { preset in
                            Text(preset.title).tag(preset)
                        }
                    }
                    .labelsHidden()
                }

                DropletSliderRow(
                    title: "Corner radius",
                    value: "\(Int(settings.radius)) pt",
                    binding: $settings.radius,
                    range: 4...40,
                    step: 1
                )
            }
        }
    }

    // MARK: - Placement and curvature section

    private var placementAndCurvatureSection: some View {
        DropletSettingsSection {
            settingsSectionHeader("Placement and curvature")
        } content: {
            DropletSettingsCard {
                DropletGroupedPickerRow(
                    title: "Curve style",
                    icon: "circle.and.line.horizontal",
                    subtitle: "Choose between Apple's G2 squircle curve or classic circular arcs"
                ) {
                    Picker("Curve style", selection: $settings.style) {
                        ForEach(CornerStyle.allCases, id: \.self) { style in
                            Text(style.title).tag(style)
                        }
                    }
                    .labelsHidden()
                }

                DropletGroupedPickerRow(
                    title: "Corners to round",
                    icon: "rectangle.inset.filled",
                    subtitle: "MacBooks with a notch only need bottom corners rounded"
                ) {
                    Picker("Corners", selection: $settings.targetCorners) {
                        ForEach(TargetCorners.allCases, id: \.self) { target in
                            Text(target.title).tag(target)
                        }
                    }
                    .labelsHidden()
                }

                DropletGroupedPickerRow(
                    title: "Active displays",
                    icon: "laptopcomputer.and.ipad",
                    subtitle: "Select which connected displays display rounded corners"
                ) {
                    Picker("Displays", selection: $settings.targetDisplays) {
                        ForEach(TargetDisplays.allCases, id: \.self) { display in
                            Text(display.title).tag(display)
                        }
                    }
                    .labelsHidden()
                }

                DropletControlRow(
                    title: "Lock screen and screen saver",
                    infoTip: "macOS strictly isolates the lock screen and screen saver inside loginwindow for system security, preventing third-party window overlays from drawing above them."
                ) {
                    Text("Restricted by macOS")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}


