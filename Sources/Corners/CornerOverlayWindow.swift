// droppykit-lint: allow-file own-window: screen corner overlay windows; DroppyKit has no whole-screen overlay surface
//
//  CornerOverlayWindow.swift
//  Corners
//

import AppKit
import Foundation

final class CornerOverlayWindow: NSPanel {
    let corner: CornerPosition
    let maskView: CornerMaskView

    static func calculateFrame(for corner: CornerPosition, on screen: NSScreen, radius: CGFloat) -> NSRect {
        let f = screen.frame
        guard radius > 0, !radius.isNaN, !radius.isInfinite, f.width > 0, f.height > 0, !f.origin.x.isNaN, !f.origin.y.isNaN else {
            return NSRect.zero
        }
        let clampedRadius = min(radius, min(f.width / 2, f.height / 2))
        guard clampedRadius > 0 else { return NSRect.zero }

        switch corner {
        case .bottomLeft:
            return NSRect(x: f.minX, y: f.minY, width: clampedRadius, height: clampedRadius)
        case .bottomRight:
            return NSRect(x: f.maxX - clampedRadius, y: f.minY, width: clampedRadius, height: clampedRadius)
        case .topLeft:
            return NSRect(x: f.minX, y: f.maxY - clampedRadius, width: clampedRadius, height: clampedRadius)
        case .topRight:
            return NSRect(x: f.maxX - clampedRadius, y: f.maxY - clampedRadius, width: clampedRadius, height: clampedRadius)
        }
    }

    init(corner: CornerPosition, screen: NSScreen, radius: CGFloat, style: CornerStyle) {
        self.corner = corner
        let rect = Self.calculateFrame(for: corner, on: screen, radius: radius)
        self.maskView = CornerMaskView(corner: corner, radius: rect.width, style: style)

        super.init(
            contentRect: rect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        ignoresMouseEvents = true
        isFloatingPanel = true
        hidesOnDeactivate = false
        canBecomeVisibleWithoutLogin = true
        level = NSWindow.Level(Int(CGWindowLevelForKey(.screenSaverWindow)) + 1)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        isReleasedWhenClosed = false
        sharingType = .none

        contentView = maskView
    }

    func update(screen: NSScreen, radius: CGFloat, style: CornerStyle) {
        let newFrame = Self.calculateFrame(for: corner, on: screen, radius: radius)
        guard newFrame.width > 0, newFrame.height > 0 else { return }
        let clampedRadius = newFrame.width
        if frame != newFrame {
            setFrame(newFrame, display: true)
            maskView.frame = NSRect(x: 0, y: 0, width: clampedRadius, height: clampedRadius)
        }
        maskView.radius = clampedRadius
        maskView.style = style
    }

    func tearDown() {
        orderOut(nil)
        contentView = nil
        close()
    }
}
