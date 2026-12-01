//
//  CornersSettings.swift
//  Corners
//

import AppKit
import Combine
import DroppyKit
import Foundation
import SwiftUI

public enum CornerStyle: String, CaseIterable, Codable, Sendable {
    case squircle = "squircle"
    case circular = "circular"

    public var title: String {
        switch self {
        case .squircle: return "Continuous (squircle)"
        case .circular: return "Circular"
        }
    }
}

public enum TargetCorners: String, CaseIterable, Codable, Sendable {
    case bottomOnly = "bottomOnly"
    case allFour = "allFour"

    public var title: String {
        switch self {
        case .bottomOnly: return "Bottom only"
        case .allFour: return "All four corners"
        }
    }
}

public enum TargetDisplays: String, CaseIterable, Codable, Sendable {
    case allDisplays = "allDisplays"
    case builtInOnly = "builtInOnly"
    case externalOnly = "externalOnly"

    public var title: String {
        switch self {
        case .allDisplays: return "All displays"
        case .builtInOnly: return "Built-in display"
        case .externalOnly: return "External displays"
        }
    }
}

public enum CornerPreset: String, CaseIterable, Identifiable, Codable, Sendable {
    case mbp = "mbp"
    case proled = "proled"
    case mba = "mba"
    case subtle = "subtle"
    case deep = "deep"
    case custom = "custom"

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .mbp: return "MacBook Pro Liquid Retina"
        case .proled: return "MacBook Pro PROLED XDR"
        case .mba: return "MacBook Air"
        case .subtle: return "Subtle"
        case .deep: return "Deep CRT"
        case .custom: return "Custom"
        }
    }

    public var configuration: (radius: CGFloat, style: CornerStyle)? {
        switch self {
        case .mbp: return (18, .squircle)
        case .proled: return (26, .squircle)
        case .mba: return (16, .squircle)
        case .subtle: return (10, .squircle)
        case .deep: return (32, .circular)
        case .custom: return nil
        }
    }
}

@MainActor
public final class CornersSettings: ObservableObject {
    private enum Keys {
        static let isEnabled = "corners.isEnabled"
        static let radius = "corners.radius"
        static let style = "corners.style"
        static let targetCorners = "corners.targetCorners"
        static let targetDisplays = "corners.targetDisplays"
        static let preset = "corners.preset"
        static let toggleShortcut = "corners.toggleShortcut"
    }

    private var host: DropletHost?
    private var isUpdatingPresetInternally = false
    private var isLoading = false

    @Published public var isEnabled: Bool = true {
        didSet { save() }
    }

    @Published public var radius: CGFloat = 18 {
        didSet {
            if !isLoading && !isUpdatingPresetInternally {
                updatePresetFromCurrentValues()
            }
            save()
        }
    }

    @Published public var style: CornerStyle = .squircle {
        didSet {
            if !isLoading && !isUpdatingPresetInternally {
                updatePresetFromCurrentValues()
            }
            save()
        }
    }

    @Published public var preset: CornerPreset = .mbp {
        didSet {
            if !isLoading, let config = preset.configuration {
                isUpdatingPresetInternally = true
                radius = config.radius
                style = config.style
                isUpdatingPresetInternally = false
            }
            save()
        }
    }

    @Published public var targetCorners: TargetCorners = .bottomOnly {
        didSet { save() }
    }

    @Published public var targetDisplays: TargetDisplays = .allDisplays {
        didSet { save() }
    }

    @Published public var toggleShortcut: DropletKeyboardShortcut? {
        didSet { save() }
    }

    public init(host: DropletHost? = nil) {
        self.host = host
        load()
    }

    public func setHost(_ host: DropletHost) {
        self.host = host
        load()
    }

    private func updatePresetFromCurrentValues() {
        for candidate in CornerPreset.allCases where candidate != .custom {
            if let config = candidate.configuration,
               config.radius == radius && config.style == style {
                preset = candidate
                return
            }
        }
        preset = .custom
    }

    private func load() {
        guard let preferences = host?.preferences else { return }
        // Guard against didSet -> save() overwriting remaining keys with defaults mid-load.
        isLoading = true
        defer { isLoading = false }

        if let storedEnabled = preferences.value(forKey: Keys.isEnabled, as: Bool.self) {
            isEnabled = storedEnabled
        }
        if let storedRadius = preferences.value(forKey: Keys.radius, as: Double.self) {
            radius = CGFloat(storedRadius)
        }
        if let storedStyle = preferences.value(forKey: Keys.style, as: String.self),
           let parsedStyle = CornerStyle(rawValue: storedStyle) {
            style = parsedStyle
        }
        if let storedPreset = preferences.value(forKey: Keys.preset, as: String.self),
           let parsedPreset = CornerPreset(rawValue: storedPreset) {
            preset = parsedPreset
        } else {
            updatePresetFromCurrentValues()
        }
        if let storedCorners = preferences.value(forKey: Keys.targetCorners, as: String.self),
           let parsedCorners = TargetCorners(rawValue: storedCorners) {
            targetCorners = parsedCorners
        }
        if let storedDisplays = preferences.value(forKey: Keys.targetDisplays, as: String.self),
           let parsedDisplays = TargetDisplays(rawValue: storedDisplays) {
            targetDisplays = parsedDisplays
        }
        if let storedShortcut = preferences.value(forKey: Keys.toggleShortcut, as: DropletKeyboardShortcut.self) {
            toggleShortcut = storedShortcut
        }
    }

    private func save() {
        guard !isLoading, let preferences = host?.preferences else { return }
        preferences.setValue(isEnabled, forKey: Keys.isEnabled)
        preferences.setValue(Double(radius), forKey: Keys.radius)
        preferences.setValue(style.rawValue, forKey: Keys.style)
        preferences.setValue(preset.rawValue, forKey: Keys.preset)
        preferences.setValue(targetCorners.rawValue, forKey: Keys.targetCorners)
        preferences.setValue(targetDisplays.rawValue, forKey: Keys.targetDisplays)
        preferences.setValue(toggleShortcut, forKey: Keys.toggleShortcut)
    }
}

// MARK: - DropletKeyboardShortcut Display

extension DropletKeyboardShortcut {
    public var displayString: String {
        var str = ""
        let flags = NSEvent.ModifierFlags(rawValue: modifiers)
        if flags.contains(.control) { str += "⌃" }
        if flags.contains(.option) { str += "⌥" }
        if flags.contains(.shift) { str += "⇧" }
        if flags.contains(.command) { str += "⌘" }
        str += Self.keyString(for: keyCode)
        return str
    }

    private static func keyString(for keyCode: UInt16) -> String {
        switch Int(keyCode) {
        case 0: return "A"; case 1: return "S"; case 2: return "D"; case 3: return "F"
        case 4: return "H"; case 5: return "G"; case 6: return "Z"; case 7: return "X"
        case 8: return "C"; case 9: return "V"; case 11: return "B"; case 12: return "Q"
        case 13: return "W"; case 14: return "E"; case 15: return "R"; case 16: return "Y"
        case 17: return "T"; case 18: return "1"; case 19: return "2"; case 20: return "3"
        case 21: return "4"; case 22: return "6"; case 23: return "5"; case 24: return "="
        case 25: return "9"; case 26: return "7"; case 27: return "-"; case 28: return "8"
        case 29: return "0"; case 30: return "]"; case 31: return "O"; case 32: return "U"
        case 33: return "["; case 34: return "I"; case 35: return "P"; case 37: return "L"
        case 38: return "J"; case 39: return "'"; case 40: return "K"; case 41: return ";"
        case 42: return "\\"; case 43: return ","; case 44: return "/"; case 45: return "N"
        case 46: return "M"; case 47: return "."; case 50: return "`"
        case 36: return "↩"; case 48: return "⇥"; case 49: return "␣"; case 51: return "⌫"
        case 53: return "⎋"
        case 123: return "←"; case 124: return "→"; case 125: return "↓"; case 126: return "↑"
        default: return ""
        }
    }
}
