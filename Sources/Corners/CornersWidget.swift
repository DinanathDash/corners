//
//  CornersWidget.swift
//  Corners
//

import DroppyKit
import SwiftUI

struct CornersWidget: View {
    @ObservedObject var droplet: CornersDroplet
    @ObservedObject var settings: CornersSettings
    @Environment(\.dropletWidgetLayout) private var layout

    init(droplet: CornersDroplet) {
        self.droplet = droplet
        self.settings = droplet.engine.settings
    }

    private var isEnabled: Bool { settings.isEnabled }
    private var headerControlSize: CGFloat { layout?.metrics.headerControlSize ?? 28 }

    var body: some View {
        DropletWidgetComposition {
            // Full solo layout
            ShelfWidgetScaffold("Corners", systemImage: "display") {
                playPauseButton
            } content: {
                VStack(alignment: .leading, spacing: 4) {
                    ShelfWidgetReadout(
                        isEnabled ? "\(Int(settings.radius)) pt" : "Paused"
                    )
                    ShelfWidgetValueRow(
                        "Curve",
                        value: settings.style == .squircle ? "Squircle (G2)" : "Circular"
                    )
                    ShelfWidgetValueRow(
                        "Placement",
                        value: settings.targetCorners == .bottomOnly ? "Bottom corners" : "All four corners"
                    )
                }
                .opacity(isEnabled ? 1.0 : 0.45)
            }
        } split: {
            // Paired / grouped row layout
            ShelfWidgetScaffold("Corners", systemImage: "display") {
                playPauseButton
            } content: {
                VStack(alignment: .leading, spacing: 2) {
                    ShelfWidgetReadout(
                        isEnabled ? "\(Int(settings.radius)) pt" : "Paused"
                    )
                    Text(isEnabled ? settings.preset.title : "Paused")
                        .font(.caption2)
                        .lineLimit(1)
                        .foregroundStyle(AdaptiveColors.notchSurfaceSecondaryText)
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
                usesAdaptiveForegrounds: layout?.usesAdaptiveForegrounds ?? false
            )
        )
        .help(isEnabled ? "Pause rounded corners" : "Resume rounded corners")
        .accessibilityLabel(isEnabled ? "Pause rounded corners" : "Resume rounded corners")
    }
}
