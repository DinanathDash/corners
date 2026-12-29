//
//  CornersHUD.swift
//  Corners
//

import AppKit
@_weakLinked import DroppyKit
import SwiftUI

@MainActor
enum CornersHUD {
    static let toggleHUDID = "corners.toggle.hud"

    /// Presents Droppy's Island Notification Pill when rounded corners are paused or resumed.
    static func presentToggle(
        isEnabled: Bool,
        radius: CGFloat,
        host: DropletHost?
    ) {
        guard let host, host.isGranted(.hud) else { return }

        let title = isEnabled
            ? String(dropletLocalized: "Corners active")
            : String(dropletLocalized: "Corners paused")
        let message = isEnabled
            ? String(format: String(dropletLocalized: "Display corners rounded (%d pt)"), Int(radius))
            : String(dropletLocalized: "Display corners paused")
        let systemImage = isEnabled ? "play.fill" : "pause.fill"
        let tint: Color = isEnabled ? .green : .orange
        let trailingText = isEnabled ? "\(Int(radius)) pt" : String(dropletLocalized: "Paused")
        let label = isEnabled
            ? String(format: String(dropletLocalized: "Corners active (%d pt)"), Int(radius))
            : String(dropletLocalized: "Corners paused")

        let card = DropletHUDCard(
            title: title,
            message: message,
            art: DropletHUDArt {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(tint)
            },
            systemImage: systemImage,
            tint: tint,
            progress: nil,
            trailingText: trailingText,
            actions: []
        )

        let request = DropletHUDRequest(
            id: toggleHUDID,
            duration: 2.0,
            priority: .normal,
            accessibilityLabel: label,
            card: card,
            isExpanded: true
        ) {
            Image(systemName: systemImage)
                .font(.system(size: DroppyLiveActivityMetrics.iconSize, weight: .semibold))
                .foregroundStyle(tint)
        } trailing: {
            Text(verbatim: trailingText)
                .font(.system(size: 12, weight: .medium))
        }

        _ = host.hud.present(request)
    }

    static func dismiss(host: DropletHost?) {
        host?.hud.dismiss(id: toggleHUDID)
    }
}
