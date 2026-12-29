//
//  CornersCommandCenter.swift
//  Corners
//

@_weakLinked import DroppyKit
import SwiftUI

extension CornersDroplet: CommandCenterTileProviding {
    public static let toggleTileID: DropletCommandCenterTileID = "corners.toggle"
    public static let radiusTileID: DropletCommandCenterTileID = "corners.radius"

    public var commandCenterTiles: [DropletCommandCenterTileDescriptor] {
        [
            DropletCommandCenterTileDescriptor(
                id: Self.toggleTileID,
                title: String(dropletLocalized: "Rounded corners"),
                subtitle: String(dropletLocalized: "Pause or resume screen corner rounding"),
                systemImage: "display",
                supportedSizes: [.small, .wide, .large],
                defaultSize: .wide,
                supportsIslandCompact: true,
                supportsDetailPopover: true
            ),
            DropletCommandCenterTileDescriptor(
                id: Self.radiusTileID,
                title: String(dropletLocalized: "Corner radius"),
                subtitle: String(dropletLocalized: "Adjust screen corner rounding in points"),
                systemImage: "slider.horizontal.3",
                supportedSizes: [.wide, .tall, .large],
                defaultSize: .wide,
                supportsIslandCompact: false,
                supportsDetailPopover: true
            )
        ]
    }

    public func makeCommandCenterTileView(
        _ tileID: DropletCommandCenterTileID,
        context: DropletCommandCenterTileContext
    ) -> AnyView {
        switch tileID {
        case Self.radiusTileID:
            return AnyView(CornersRadiusCommandTile(settings: engine.settings, context: context))
        default:
            return AnyView(
                CornersToggleCommandTile(settings: engine.settings, context: context) { [weak self] in
                    self?.toggleEnabled(showHUD: false)
                }
            )
        }
    }

    public func makeCommandCenterDetailPopover(
        _ tileID: DropletCommandCenterTileID,
        context: DropletCommandCenterDetailContext
    ) -> AnyView? {
        guard tileID == Self.toggleTileID || tileID == Self.radiusTileID else { return nil }
        return AnyView(
            CornersCommandCenterDetailView(
                engine: engine,
                context: context,
                onToggle: { [weak self] in
                    self?.toggleEnabled(showHUD: false)
                }
            )
        )
    }
}

private struct CornersToggleCommandTile: View {
    @ObservedObject var settings: CornersSettings
    let context: DropletCommandCenterTileContext
    let onToggle: @MainActor @Sendable () -> Void

    private var subtitle: String {
        guard settings.isEnabled else {
            return String(dropletLocalized: "Paused")
        }
        return "\(Int(settings.radius)) pt"
    }

    var body: some View {
        DropletCommandCenterToggleTile(
            title: String(dropletLocalized: "Rounded corners"),
            subtitle: subtitle,
            systemImage: "display",
            isOn: settings.isEnabled,
            accentColor: AdaptiveColors.selectionBlueAuto,
            target: context.target,
            isEditing: context.isEditing
        ) {
            guard context.isLive, !context.isPreview, !context.isEditing else { return }
            onToggle()
        }
    }
}

private struct CornersRadiusCommandTile: View {
    @ObservedObject var settings: CornersSettings
    let context: DropletCommandCenterTileContext

    private var radiusBinding: Binding<Double> {
        Binding(
            get: { Double(settings.radius) },
            set: { newValue in
                guard context.isLive, !context.isPreview, !context.isEditing else { return }
                let rounded = newValue.rounded()
                if Double(settings.radius) != rounded {
                    settings.radius = CGFloat(rounded)
                }
            }
        )
    }

    var body: some View {
        DropletCommandCenterSliderTile(
            title: String(dropletLocalized: "Corner radius"),
            systemImage: "display",
            value: radiusBinding,
            in: 4...40,
            valueLabel: "\(Int(settings.radius)) pt",
            accentColor: AdaptiveColors.selectionBlueAuto,
            target: context.target,
            isEditing: context.isEditing
        )
    }
}

private struct CornersCommandCenterDetailView: View {
    @ObservedObject var engine: CornersEngine
    @ObservedObject var settings: CornersSettings
    let context: DropletCommandCenterDetailContext
    let onToggle: @MainActor @Sendable () -> Void

    init(
        engine: CornersEngine,
        context: DropletCommandCenterDetailContext,
        onToggle: @escaping @MainActor @Sendable () -> Void
    ) {
        self.engine = engine
        self.settings = engine.settings
        self.context = context
        self.onToggle = onToggle
    }

    private var isEnabled: Bool { settings.isEnabled }

    var body: some View {
        VStack(alignment: .leading, spacing: DroppySpacing.md) {
            HStack(spacing: DroppySpacing.sm) {
                Button {
                    context.dismissDetail()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(DroppyWashCircleButtonStyle(diameter: 26, tone: .neutral, usesAdaptiveForegrounds: true))
                .accessibilityLabel(Text(verbatim: String(dropletLocalized: "Back")))

                VStack(alignment: .leading, spacing: 1) {
                    DropletText("Corners")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AdaptiveColors.primaryTextAuto)
                    Text(verbatim: isEnabled ? String(dropletLocalized: "Active") : String(dropletLocalized: "Paused"))
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                Button {
                    onToggle()
                } label: {
                    Image(systemName: isEnabled ? "pause.fill" : "play.fill")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(DroppyWashCircleButtonStyle(diameter: 26, tone: .neutral, usesAdaptiveForegrounds: true))
                .accessibilityLabel(
                    Text(verbatim: isEnabled
                        ? String(dropletLocalized: "Pause rounded corners")
                        : String(dropletLocalized: "Resume rounded corners"))
                )
            }

            VStack(alignment: .leading, spacing: DroppySpacing.xs) {
                HStack {
                    DropletText("Corner radius")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(AdaptiveColors.primaryTextAuto)
                    Spacer(minLength: 4)
                    Text(verbatim: "\(Int(settings.radius)) pt")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Slider(
                    value: Binding(
                        get: { Double(settings.radius) },
                        set: { settings.radius = CGFloat($0.rounded()) }
                    ),
                    in: 4...40,
                    step: 1
                )
                .controlSize(.small)
            }

            VStack(alignment: .leading, spacing: DroppySpacing.xs) {
                detailRow(
                    symbol: settings.preset.systemImage,
                    label: String(dropletLocalized: "Preset"),
                    value: settings.preset.title
                )
                detailRow(
                    symbol: settings.style.systemImage,
                    label: String(dropletLocalized: "Curve style"),
                    value: settings.style.title
                )
                detailRow(
                    symbol: settings.targetCorners.systemImage,
                    label: String(dropletLocalized: "Corners to round"),
                    value: settings.targetCorners.title
                )
                detailRow(
                    symbol: settings.targetDisplays.systemImage,
                    label: String(dropletLocalized: "Active displays"),
                    value: settings.targetDisplays.title
                )
            }

            Divider()

            HStack {
                Spacer(minLength: 0)
                Button {
                    context.dismissPanel()
                    _ = engine.host?.workspace.openSettings()
                } label: {
                    DropletText("Settings…")
                }
                .controlSize(.small)
            }
        }
        .padding(DroppySpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func detailRow(symbol: String, label: String, value: String) -> some View {
        HStack(spacing: DroppySpacing.xsm) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(isEnabled ? Color.blue : .secondary)
                .frame(width: 16, alignment: .center)
            Text(verbatim: label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(AdaptiveColors.primaryTextAuto)
            Spacer(minLength: 4)
            Text(verbatim: value)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }
}
