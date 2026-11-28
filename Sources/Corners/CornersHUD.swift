//
//  CornersHUD.swift
//  Corners
//

import AppKit
import DroppyKit
import SwiftUI

@MainActor
enum CornersHUD {
    static let toggleHUDID = "corners.toggle.hud"

    static func presentToggle(
        isEnabled: Bool,
        radius: CGFloat,
        host: DropletHost?,
        droplet: CornersDroplet?
    ) {
        guard let host, host.isGranted(.hud) else { return }

        let title = isEnabled ? "Corners active" : "Corners paused"
        let message = isEnabled
            ? "Display corners rounded (\(Int(radius)) pt)"
            : "Display corners paused"
        let systemImage = isEnabled ? "display" : "display.trianglebadge.exclamationmark"
        let tint: Color = isEnabled ? .green : .orange
        let trailingText = isEnabled ? "\(Int(radius)) pt" : "Off"
        let label = isEnabled ? "Corners active (\(Int(radius)) pt)" : "Corners paused"

        let actions = [
            DropletHUDAction(title: isEnabled ? "Pause" : "Resume") { [weak droplet] in
                droplet?.toggleEnabled(showHUD: true)
            },
            DropletHUDAction(title: "Settings", isPrimary: true) {
                _ = host.workspace.openSettings()
            }
        ]

        let card = DropletHUDCard(
            title: title,
            message: message,
            art: DropletHUDArt {
                CornerCardArt(isEnabled: isEnabled)
            },
            systemImage: systemImage,
            tint: tint,
            progress: nil,
            trailingText: trailingText,
            actions: actions
        )

        let request = DropletHUDRequest(
            id: toggleHUDID,
            duration: 3.0,
            priority: .normal,
            accessibilityLabel: label,
            card: card,
            isExpanded: true
        ) {
            CornerThumbnailView(isEnabled: isEnabled, size: 24)
        } trailing: {
            Text(trailingText)
                .font(.system(size: 12, weight: .medium))
        }

        _ = host.hud.present(request)
    }

    static func dismiss(host: DropletHost?) {
        host?.hud.dismiss(id: toggleHUDID)
    }
}

// MARK: - HUD Card Art & Thumbnail

struct CornerCardArt: View {
    let isEnabled: Bool

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.black.opacity(0.4))
            Image(systemName: isEnabled ? "display" : "display.trianglebadge.exclamationmark")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(isEnabled ? Color.green : Color.orange)
        }
        .frame(width: 40, height: 40)
    }
}

struct CornerThumbnailView: View {
    let isEnabled: Bool
    var size: CGFloat = 24

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Color.black.opacity(0.35))
            Image(systemName: isEnabled ? "display" : "display.trianglebadge.exclamationmark")
                .font(.system(size: size * 0.6, weight: .semibold))
                .foregroundStyle(isEnabled ? Color.green : Color.orange)
        }
        .frame(width: size, height: size)
    }
}
