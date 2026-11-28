//
//  CornerMaskShape.swift
//  Corners
//

import AppKit
import Foundation

public enum CornerPosition: String, CaseIterable, Sendable {
    case bottomLeft
    case bottomRight
    case topLeft
    case topRight
}

final class CornerMaskView: NSView {
    var corner: CornerPosition {
        didSet { if corner != oldValue { setNeedsDisplay(bounds) } }
    }
    var radius: CGFloat {
        didSet { if radius != oldValue { setNeedsDisplay(bounds) } }
    }
    var style: CornerStyle {
        didSet { if style != oldValue { setNeedsDisplay(bounds) } }
    }

    init(corner: CornerPosition, radius: CGFloat, style: CornerStyle) {
        self.corner = corner
        self.radius = radius
        self.style = style
        super.init(frame: NSRect(x: 0, y: 0, width: radius, height: radius))
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        guard radius > 0, !radius.isNaN, !radius.isInfinite, bounds.width > 0, bounds.height > 0 else { return }

        let r = bounds.width
        let path = NSBezierPath()

        switch corner {
        case .bottomLeft:
            path.move(to: NSPoint(x: 0, y: 0))
            path.line(to: NSPoint(x: 0, y: r))
            if style == .circular {
                path.appendArc(
                    withCenter: NSPoint(x: r, y: r),
                    radius: r,
                    startAngle: 180,
                    endAngle: 270,
                    clockwise: false
                )
            } else {
                path.curve(
                    to: NSPoint(x: r, y: 0),
                    controlPoint1: NSPoint(x: 0, y: 0.38 * r),
                    controlPoint2: NSPoint(x: 0.38 * r, y: 0)
                )
            }
            path.line(to: NSPoint(x: 0, y: 0))
            path.close()

        case .bottomRight:
            path.move(to: NSPoint(x: r, y: 0))
            path.line(to: NSPoint(x: 0, y: 0))
            if style == .circular {
                path.appendArc(
                    withCenter: NSPoint(x: 0, y: r),
                    radius: r,
                    startAngle: 270,
                    endAngle: 360,
                    clockwise: false
                )
            } else {
                path.curve(
                    to: NSPoint(x: r, y: r),
                    controlPoint1: NSPoint(x: 0.62 * r, y: 0),
                    controlPoint2: NSPoint(x: r, y: 0.38 * r)
                )
            }
            path.line(to: NSPoint(x: r, y: 0))
            path.close()

        case .topLeft:
            path.move(to: NSPoint(x: 0, y: r))
            path.line(to: NSPoint(x: 0, y: 0))
            if style == .circular {
                path.appendArc(
                    withCenter: NSPoint(x: r, y: 0),
                    radius: r,
                    startAngle: 180,
                    endAngle: 90,
                    clockwise: true
                )
            } else {
                path.curve(
                    to: NSPoint(x: r, y: r),
                    controlPoint1: NSPoint(x: 0, y: 0.62 * r),
                    controlPoint2: NSPoint(x: 0.38 * r, y: r)
                )
            }
            path.line(to: NSPoint(x: 0, y: r))
            path.close()

        case .topRight:
            path.move(to: NSPoint(x: r, y: r))
            path.line(to: NSPoint(x: r, y: 0))
            if style == .circular {
                path.appendArc(
                    withCenter: NSPoint(x: 0, y: 0),
                    radius: r,
                    startAngle: 0,
                    endAngle: 90,
                    clockwise: false
                )
            } else {
                path.curve(
                    to: NSPoint(x: 0, y: r),
                    controlPoint1: NSPoint(x: r, y: 0.62 * r),
                    controlPoint2: NSPoint(x: 0.62 * r, y: r)
                )
            }
            path.line(to: NSPoint(x: r, y: r))
            path.close()
        }

        NSColor.black.setFill()
        path.fill()
    }
}
