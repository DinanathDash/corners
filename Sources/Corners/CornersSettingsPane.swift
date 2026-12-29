//
//  CornersSettingsPane.swift
//  Corners
//

import AppKit
@_weakLinked import DroppyKit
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
            engine.refreshShortcutLabel()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            engine.refreshShortcutLabel()
        }
    }

    // MARK: - General section

    private var generalSection: some View {
        DropletSettingsSection {
            settingsSectionHeader(LocalizedStringKey(String(dropletLocalized: "General")))
        } content: {
            DropletSettingsCard {
                DropletToggleRow(
                    title: String(dropletLocalized: "Rounded corners"),
                    subtitle: String(dropletLocalized: "Overlays smooth rounded corners on your Mac's screen."),
                    isOn: $settings.isEnabled
                )
                .dropletSettingsSearchAnchor("corners.enabled")

                DropletControlRow(
                    title: String(dropletLocalized: "Keyboard shortcut"),
                    infoTip: String(dropletLocalized: "Set or change the shortcut on Droppy's Shortcuts page.")
                ) {
                    Button(engine.shortcutLabel) {
                        _ = engine.host?.workspace.openShortcuts()
                    }
                    .help(String(dropletLocalized: "Set on Droppy's Shortcuts page"))
                }
                .dropletSettingsSearchAnchor("corners.shortcut")

                settingsUnifiedPickerRow(
                    title: String(dropletLocalized: "Preset"),
                    subtitle: String(dropletLocalized: "Hardware-matched curves for popular Apple displays."),
                    options: CornerPreset.allCases,
                    groupPosition: .middle,
                    isSelected: { settings.preset == $0 },
                    action: { settings.preset = $0 }
                ) { preset, isSelected, isEnabled in
                    settingsUnifiedSegmentLabel(
                        icon: preset.systemImage,
                        title: preset.title,
                        isSelected: isSelected,
                        isEnabled: isEnabled
                    )
                }
                .dropletSettingsSearchAnchor("corners.preset")

                DropletSliderRow(
                    title: String(dropletLocalized: "Corner radius"),
                    value: "\(Int(settings.radius)) pt",
                    binding: $settings.radius,
                    range: 4...40,
                    step: 1
                )
                .dropletSettingsSearchAnchor("corners.radius")
            }
        }
    }

    // MARK: - Placement and curvature section

    private var placementAndCurvatureSection: some View {
        DropletSettingsSection {
            settingsSectionHeader(LocalizedStringKey(String(dropletLocalized: "Placement and curvature")))
        } content: {
            DropletSettingsCard {
                settingsUnifiedPickerRow(
                    title: String(dropletLocalized: "Curve style"),
                    subtitle: String(dropletLocalized: "Choose between Apple's G2 squircle curve or classic circular arcs."),
                    options: CornerStyle.allCases,
                    groupPosition: .top,
                    isSelected: { settings.style == $0 },
                    action: { settings.style = $0 }
                ) { style, isSelected, isEnabled in
                    settingsUnifiedSegmentLabel(
                        icon: style.systemImage,
                        title: style.title,
                        isSelected: isSelected,
                        isEnabled: isEnabled
                    )
                }
                .dropletSettingsSearchAnchor("corners.style")

                settingsUnifiedPickerRow(
                    title: String(dropletLocalized: "Corners to round"),
                    subtitle: String(dropletLocalized: "MacBooks with a notch only need bottom corners rounded."),
                    options: TargetCorners.allCases,
                    groupPosition: .middle,
                    isSelected: { settings.targetCorners == $0 },
                    action: { settings.targetCorners = $0 }
                ) { target, isSelected, isEnabled in
                    settingsUnifiedSegmentLabel(
                        icon: target.systemImage,
                        title: target.title,
                        isSelected: isSelected,
                        isEnabled: isEnabled
                    )
                }
                .dropletSettingsSearchAnchor("corners.targetCorners")

                settingsUnifiedPickerRow(
                    title: String(dropletLocalized: "Active displays"),
                    subtitle: String(dropletLocalized: "Select which connected displays show rounded corners."),
                    options: TargetDisplays.allCases,
                    groupPosition: .middle,
                    isSelected: { settings.targetDisplays == $0 },
                    action: { settings.targetDisplays = $0 }
                ) { display, isSelected, isEnabled in
                    settingsUnifiedSegmentLabel(
                        icon: display.systemImage,
                        title: display.title,
                        isSelected: isSelected,
                        isEnabled: isEnabled
                    )
                }
                .dropletSettingsSearchAnchor("corners.targetDisplays")

                DropletControlRow(
                    title: String(dropletLocalized: "Lock screen and screen saver"),
                    infoTip: String(dropletLocalized: "macOS isolates the lock screen and screen saver inside loginwindow for system security, preventing third-party window overlays from drawing above them.")
                ) {
                    DropletText("Restricted by macOS")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                .dropletSettingsSearchAnchor("corners.lockScreen")
            }
        }
    }
}
