//
//  CornersThunderstorm.swift
//  Corners
//

@_weakLinked import DroppyKit
import Foundation
import SwiftUI

extension CornersDroplet: ThunderstormProviding {
    private static let toggleResultID = "toggle-corners"
    private static let settingsResultID = "open-settings"

    public var thunderstormCommands: [DropletThunderstormCommand] {
        let configuredShortcut = host?.shortcuts.currentShortcut(id: Self.toggleShortcutID)?.displayString
        return [
            DropletThunderstormCommand(
                id: Self.toggleResultID,
                title: engine.settings.isEnabled
                    ? String(dropletLocalized: "Pause rounded corners")
                    : String(dropletLocalized: "Resume rounded corners"),
                subtitle: String(dropletLocalized: "Toggle rounded display corner overlays"),
                keywords: ["corners", "rounded", "screen", "bezel", "pause", "resume", "toggle", "display"],
                alias: "corners",
                systemImage: "display",
                section: String(dropletLocalized: "Corners"),
                shortcutHint: configuredShortcut,
                isPinnedEligible: true
            ),
            DropletThunderstormCommand(
                id: Self.settingsResultID,
                title: String(dropletLocalized: "Corners settings"),
                subtitle: String(dropletLocalized: "Configure presets, radius, curve style, and displays"),
                keywords: ["corners", "settings", "preset", "radius", "squircle", "displays"],
                systemImage: "gearshape.fill",
                section: String(dropletLocalized: "Corners")
            )
        ]
    }

    public var thunderstormSlashCommands: [DropletThunderstormSlashCommand] {
        [
            DropletThunderstormSlashCommand(
                id: "corners",
                command: "corners",
                title: String(dropletLocalized: "Corners"),
                subtitle: String(dropletLocalized: "Toggle rounded corners, switch presets, or change display settings"),
                systemImage: "display",
                argumentPlaceholder: String(dropletLocalized: "Search presets, curve style, or displays…"),
                availableInAI: true
            )
        ]
    }

    public func searchThunderstorm(
        query: String,
        context: DropletThunderstormSearchContext
    ) async -> [DropletThunderstormResult] {
        let isScoped = context.activeScope == "corners"
        let trimmedQuery = context.normalizedQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuery.isEmpty && !isScoped {
            return []
        }

        let sectionTitle = String(dropletLocalized: "Corners")
        let settings = engine.settings
        var results: [DropletThunderstormResult] = []

        func matches(_ haystacks: [String]) -> Bool {
            if isScoped && trimmedQuery.isEmpty { return true }
            return haystacks.contains { $0.localizedCaseInsensitiveContains(trimmedQuery) }
        }

        let statusTitle = settings.isEnabled
            ? String(dropletLocalized: "Pause rounded corners")
            : String(dropletLocalized: "Resume rounded corners")
        let statusSubtitle = settings.isEnabled
            ? String(format: String(dropletLocalized: "Active · %d pt"), Int(settings.radius))
            : String(dropletLocalized: "Paused")

        if isScoped || matches([statusTitle, statusSubtitle, "corners", "rounded", "toggle", "pause", "resume", "active", "paused"]) {
            results.append(
                DropletThunderstormResult(
                    id: Self.toggleResultID,
                    title: statusTitle,
                    subtitle: statusSubtitle,
                    section: sectionTitle,
                    icon: .symbol(settings.isEnabled ? "display" : "pause.circle.fill"),
                    relevance: 0.95,
                    hasPreview: true,
                    isPinnedEligible: true
                )
            )
        }

        for (index, preset) in CornerPreset.allCases.filter({ $0 != .custom }).enumerated() {
            let isSelected = settings.preset == preset
            let radiusText = preset.configuration.map { "\(Int($0.radius)) pt" } ?? ""
            if matches([preset.title, preset.rawValue, "preset", "corners", radiusText]) {
                results.append(
                    DropletThunderstormResult(
                        id: "preset:\(preset.rawValue)",
                        title: preset.title,
                        subtitle: isSelected
                            ? String(dropletLocalized: "Selected preset")
                            : String(dropletLocalized: "Apply display preset"),
                        section: sectionTitle,
                        icon: .symbol(preset.systemImage),
                        relevance: max(0.5, 0.88 - Double(index) * 0.03),
                        badges: radiusText.isEmpty ? [] : [radiusText],
                        hasPreview: true
                    )
                )
            }
        }

        for style in CornerStyle.allCases {
            let isSelected = settings.style == style
            if matches([style.title, style.rawValue, "curve", "style", "squircle", "circular", "g2", "corners"]) {
                results.append(
                    DropletThunderstormResult(
                        id: "style:\(style.rawValue)",
                        title: style.title,
                        subtitle: isSelected
                            ? String(dropletLocalized: "Active curve style")
                            : String(dropletLocalized: "Switch curve style"),
                        section: sectionTitle,
                        icon: .symbol(style.systemImage),
                        relevance: 0.65,
                        hasPreview: true
                    )
                )
            }
        }

        for target in TargetCorners.allCases {
            let isSelected = settings.targetCorners == target
            if matches([target.title, target.rawValue, "placement", "bottom", "four", "notch", "corners"]) {
                results.append(
                    DropletThunderstormResult(
                        id: "target:\(target.rawValue)",
                        title: target.title,
                        subtitle: isSelected
                            ? String(dropletLocalized: "Active placement")
                            : String(dropletLocalized: "Switch corner placement"),
                        section: sectionTitle,
                        icon: .symbol(target.systemImage),
                        relevance: 0.58,
                        hasPreview: true
                    )
                )
            }
        }

        for display in TargetDisplays.allCases {
            let isSelected = settings.targetDisplays == display
            if matches([display.title, display.rawValue, "display", "monitor", "screen", "builtin", "external", "corners"]) {
                results.append(
                    DropletThunderstormResult(
                        id: "display:\(display.rawValue)",
                        title: display.title,
                        subtitle: isSelected
                            ? String(dropletLocalized: "Active display target")
                            : String(dropletLocalized: "Switch display target"),
                        section: sectionTitle,
                        icon: .symbol(display.systemImage),
                        relevance: 0.52,
                        hasPreview: true
                    )
                )
            }
        }

        return Array(results.prefix(max(1, context.maxResults)))
    }

    public func makeThunderstormPreview(
        for resultID: String,
        context: DropletThunderstormPreviewContext
    ) -> AnyView? {
        AnyView(CornersThunderstormPreview(settings: engine.settings, resultID: resultID))
    }

    public func thunderstormActions(for resultID: String) -> [DropletThunderstormAction] {
        let settings = engine.settings
        var actions: [DropletThunderstormAction] = [
            DropletThunderstormAction(
                id: Self.toggleResultID,
                title: settings.isEnabled
                    ? String(dropletLocalized: "Pause rounded corners")
                    : String(dropletLocalized: "Resume rounded corners"),
                systemImage: settings.isEnabled ? "pause.fill" : "play.fill"
            )
        ]

        if let preset = parsePreset(from: resultID) {
            actions.insert(
                DropletThunderstormAction(
                    id: "preset:\(preset.rawValue)",
                    title: preset.title,
                    systemImage: preset.systemImage,
                    isEnabled: settings.preset != preset
                ),
                at: 0
            )
        } else if let style = parseStyle(from: resultID) {
            actions.insert(
                DropletThunderstormAction(
                    id: "style:\(style.rawValue)",
                    title: style.title,
                    systemImage: style.systemImage,
                    isEnabled: settings.style != style
                ),
                at: 0
            )
        } else if let target = parseTarget(from: resultID) {
            actions.insert(
                DropletThunderstormAction(
                    id: "target:\(target.rawValue)",
                    title: target.title,
                    systemImage: target.systemImage,
                    isEnabled: settings.targetCorners != target
                ),
                at: 0
            )
        } else if let display = parseDisplay(from: resultID) {
            actions.insert(
                DropletThunderstormAction(
                    id: "display:\(display.rawValue)",
                    title: display.title,
                    systemImage: display.systemImage,
                    isEnabled: settings.targetDisplays != display
                ),
                at: 0
            )
        }

        actions.append(
            DropletThunderstormAction(
                id: Self.settingsResultID,
                title: String(dropletLocalized: "Settings…"),
                systemImage: "gearshape.fill",
                group: String(dropletLocalized: "Corners")
            )
        )

        return actions
    }

    public func performThunderstormAction(
        resultID: String,
        actionID: String?,
        context: DropletThunderstormActionContext
    ) async -> DropletThunderstormOutcome {
        let effectiveID = actionID ?? resultID

        if effectiveID == Self.toggleResultID {
            toggleEnabled(showHUD: false)
            host?.feedback.play(.tick)
            return .toast(
                engine.settings.isEnabled
                    ? String(dropletLocalized: "Rounded corners on")
                    : String(dropletLocalized: "Rounded corners paused")
            )
        }

        if effectiveID == Self.settingsResultID {
            return .openSettings(pageID: nil)
        }

        if let preset = parsePreset(from: effectiveID) {
            engine.settings.preset = preset
            host?.feedback.play(.tick)
            host?.thunderstorm.invalidateResults()
            return .toast(String(format: String(dropletLocalized: "Preset: %@"), preset.title))
        }

        if let style = parseStyle(from: effectiveID) {
            engine.settings.style = style
            host?.feedback.play(.tick)
            host?.thunderstorm.invalidateResults()
            return .toast(String(format: String(dropletLocalized: "Curve style: %@"), style.title))
        }

        if let target = parseTarget(from: effectiveID) {
            engine.settings.targetCorners = target
            host?.feedback.play(.tick)
            host?.thunderstorm.invalidateResults()
            return .toast(String(format: String(dropletLocalized: "Placement: %@"), target.title))
        }

        if let display = parseDisplay(from: effectiveID) {
            engine.settings.targetDisplays = display
            host?.feedback.play(.tick)
            host?.thunderstorm.invalidateResults()
            return .toast(String(format: String(dropletLocalized: "Displays: %@"), display.title))
        }

        return .openSettings(pageID: nil)
    }

    private func parsePreset(from id: String) -> CornerPreset? {
        guard id.hasPrefix("preset:"),
              let preset = CornerPreset(rawValue: String(id.dropFirst("preset:".count))),
              preset != .custom else {
            return nil
        }
        return preset
    }

    private func parseStyle(from id: String) -> CornerStyle? {
        guard id.hasPrefix("style:") else { return nil }
        return CornerStyle(rawValue: String(id.dropFirst("style:".count)))
    }

    private func parseTarget(from id: String) -> TargetCorners? {
        guard id.hasPrefix("target:") else { return nil }
        return TargetCorners(rawValue: String(id.dropFirst("target:".count)))
    }

    private func parseDisplay(from id: String) -> TargetDisplays? {
        guard id.hasPrefix("display:") else { return nil }
        return TargetDisplays(rawValue: String(id.dropFirst("display:".count)))
    }
}

private struct CornersThunderstormPreview: View {
    @ObservedObject var settings: CornersSettings
    let resultID: String

    private var statusColor: Color {
        settings.isEnabled ? .green : .secondary
    }

    private var statusLabel: String {
        settings.isEnabled
            ? String(format: String(dropletLocalized: "Active · %d pt"), Int(settings.radius))
            : String(dropletLocalized: "Paused")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DroppySpacing.md) {
            HStack(spacing: DroppySpacing.sm) {
                Image(systemName: "display")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 2) {
                    DropletText("Corners")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(AdaptiveColors.primaryTextAuto)
                    HStack(spacing: 5) {
                        Circle()
                            .fill(statusColor)
                            .frame(width: 6, height: 6)
                        Text(verbatim: statusLabel)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
            }

            Divider()

            VStack(alignment: .leading, spacing: DroppySpacing.xs) {
                DropletText("Current setup")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)

                previewRow(
                    label: String(dropletLocalized: "Preset"),
                    value: settings.preset.title,
                    systemImage: settings.preset.systemImage,
                    isHighlighted: resultID.hasPrefix("preset:")
                )
                previewRow(
                    label: String(dropletLocalized: "Curve style"),
                    value: settings.style.title,
                    systemImage: settings.style.systemImage,
                    isHighlighted: resultID.hasPrefix("style:")
                )
                previewRow(
                    label: String(dropletLocalized: "Corners to round"),
                    value: settings.targetCorners.title,
                    systemImage: settings.targetCorners.systemImage,
                    isHighlighted: resultID.hasPrefix("target:")
                )
                previewRow(
                    label: String(dropletLocalized: "Active displays"),
                    value: settings.targetDisplays.title,
                    systemImage: settings.targetDisplays.systemImage,
                    isHighlighted: resultID.hasPrefix("display:")
                )
            }

            Spacer(minLength: 0)
        }
        .padding(DroppySpacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func previewRow(
        label: String,
        value: String,
        systemImage: String,
        isHighlighted: Bool
    ) -> some View {
        HStack(spacing: DroppySpacing.xsm) {
            Image(systemName: systemImage)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(settings.isEnabled ? Color.blue : .secondary)
                .frame(width: 16, alignment: .center)
            Text(verbatim: label)
                .font(.system(size: 12, weight: isHighlighted ? .semibold : .regular))
                .foregroundStyle(AdaptiveColors.primaryTextAuto)
                .lineLimit(1)
            Spacer(minLength: 4)
            Text(verbatim: value)
                .font(.system(size: 12))
                .foregroundStyle(settings.isEnabled ? AnyShapeStyle(AdaptiveColors.primaryTextAuto) : AnyShapeStyle(.secondary))
                .lineLimit(1)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(isHighlighted ? AdaptiveColors.selectionBlueAuto.opacity(0.14) : .clear)
        )
    }
}
