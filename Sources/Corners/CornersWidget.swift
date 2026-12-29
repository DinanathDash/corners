//
//  CornersWidget.swift
//  Corners
//

@_weakLinked import DroppyKit
import SwiftUI

struct CornersWidget: View {
    @ObservedObject var droplet: CornersDroplet
    @ObservedObject var settings: CornersSettings
    let layout: ShelfWidgetLayout

    init(droplet: CornersDroplet, layout: ShelfWidgetLayout) {
        self.droplet = droplet
        self.settings = droplet.engine.settings
        self.layout = layout
    }

    private var isEnabled: Bool { settings.isEnabled }
    private var headerControlSize: CGFloat { layout.metrics.headerControlSize }

    private var secondaryForeground: Color {
        layout.usesAdaptiveForegrounds ? .secondary : AdaptiveColors.notchSurfaceSecondaryText
    }

    var body: some View {
        ShelfWidgetScaffold(
            String(dropletLocalized: "Corners"),
            systemImage: "display",
            hidesHeaderWhenPaired: true,
            contextMenuItems: { widgetMenuItems() }
        ) {
            playPauseButton
        } content: {
            DropletWidgetComposition {
                // Full solo layout
                VStack(alignment: .leading, spacing: 4) {
                    ShelfWidgetReadout(
                        isEnabled ? "\(Int(settings.radius)) pt" : String(dropletLocalized: "Paused")
                    )
                    ShelfWidgetValueRow(
                        String(dropletLocalized: "Curve"),
                        value: settings.style == .squircle
                            ? String(dropletLocalized: "Squircle (G2)")
                            : String(dropletLocalized: "Circular")
                    )
                    ShelfWidgetValueRow(
                        String(dropletLocalized: "Placement"),
                        value: settings.targetCorners == .bottomOnly
                            ? String(dropletLocalized: "Bottom corners")
                            : String(dropletLocalized: "All four corners")
                    )
                }
                .opacity(isEnabled ? 1.0 : 0.45)
            } split: {
                // Paired / grouped row layout
                VStack(alignment: .leading, spacing: 2) {
                    ShelfWidgetReadout(
                        isEnabled ? "\(Int(settings.radius)) pt" : String(dropletLocalized: "Paused")
                    )
                    Text(verbatim: isEnabled ? settings.preset.title : String(dropletLocalized: "Paused"))
                        .font(.caption2)
                        .lineLimit(1)
                        .foregroundStyle(secondaryForeground)
                }
                .opacity(isEnabled ? 1.0 : 0.45)
            }
        }
    }

    private var playPauseButton: some View {
        Button(action: {
            droplet.toggleEnabled(showHUD: true)
        }) {
            Image(systemName: isEnabled ? "pause.fill" : "play.fill")
        }
        .buttonStyle(
            DroppyWashCircleButtonStyle(
                diameter: headerControlSize,
                tone: isEnabled ? .accent(.green) : .neutral,
                usesAdaptiveForegrounds: layout.usesAdaptiveForegrounds
            )
        )
        .help(isEnabled ? String(dropletLocalized: "Pause rounded corners") : String(dropletLocalized: "Resume rounded corners"))
        .accessibilityLabel(isEnabled ? String(dropletLocalized: "Pause rounded corners") : String(dropletLocalized: "Resume rounded corners"))
    }

    private func widgetMenuItems() -> [DropletLiquidMenuItem] {
        let presetItems = CornerPreset.allCases.filter { $0 != .custom }.map { preset in
            DropletLiquidMenuItem(
                id: "preset.\(preset.rawValue)",
                title: preset.title,
                systemImage: preset.systemImage,
                isSelected: settings.preset == preset
            ) {
                settings.preset = preset
                droplet.host?.thunderstorm.invalidateResults()
            }
        }

        return [
            DropletLiquidMenuItem(
                id: "toggle",
                title: isEnabled
                    ? String(dropletLocalized: "Pause rounded corners")
                    : String(dropletLocalized: "Resume rounded corners"),
                systemImage: isEnabled ? "pause.fill" : "play.fill"
            ) {
                droplet.toggleEnabled(showHUD: true)
            },
            DropletLiquidMenuItem(
                id: "presets",
                title: String(dropletLocalized: "Preset"),
                systemImage: "macbook",
                children: presetItems
            ),
            DropletLiquidMenuItem(
                id: "settings",
                title: String(dropletLocalized: "Settings…"),
                systemImage: "gearshape",
                beginsGroup: true
            ) {
                _ = droplet.host?.workspace.openSettings()
            }
        ]
    }
}
