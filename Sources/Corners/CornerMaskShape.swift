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
        didSet { if corner != oldValue { updatePath() } }
    }
    var radius: CGFloat {
        didSet { if radius != oldValue { updatePath() } }
    }
    var style: CornerStyle {
        didSet { if style != oldValue { updatePath() } }
    }

    private let shapeLayer = CAShapeLayer()

    init(corner: CornerPosition, radius: CGFloat, style: CornerStyle) {
        self.corner = corner
        self.radius = radius
        self.style = style
        super.init(frame: NSRect(x: 0, y: 0, width: radius, height: radius))
        wantsLayer = true
        layer?.backgroundColor = NSColor.clear.cgColor
        shapeLayer.fillColor = NSColor.black.cgColor
        shapeLayer.actions = [
            "contents": NSNull(),
            "bounds": NSNull(),
            "position": NSNull(),
            "path": NSNull()
        ]
        layer?.addSublayer(shapeLayer)
        updatePath()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layout() {
        super.layout()
        updatePath()
    }

    func cleanUp() {
        shapeLayer.removeFromSuperlayer()
        shapeLayer.path = nil
    }

    private func updatePath() {
        guard radius > 0, !radius.isNaN, !radius.isInfinite, bounds.width > 0, bounds.height > 0 else {
            shapeLayer.path = nil
            return
        }

        shapeLayer.frame = bounds
        let r = bounds.width
        let path = CGMutablePath()

        switch corner {
        case .bottomLeft:
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 0, y: r))
            if style == .circular {
                path.addArc(
                    center: CGPoint(x: r, y: r),
                    radius: r,
                    startAngle: .pi,
                    endAngle: 1.5 * .pi,
                    clockwise: false
                )
            } else {
                path.addCurve(
                    to: CGPoint(x: r, y: 0),
                    control1: CGPoint(x: 0, y: 0.38 * r),
                    control2: CGPoint(x: 0.38 * r, y: 0)
                )
            }
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.closeSubpath()

        case .bottomRight:
            path.move(to: CGPoint(x: r, y: 0))
            path.addLine(to: CGPoint(x: 0, y: 0))
            if style == .circular {
                path.addArc(
                    center: CGPoint(x: 0, y: r),
                    radius: r,
                    startAngle: 1.5 * .pi,
                    endAngle: 2 * .pi,
                    clockwise: false
                )
            } else {
                path.addCurve(
                    to: CGPoint(x: r, y: r),
                    control1: CGPoint(x: 0.62 * r, y: 0),
                    control2: CGPoint(x: r, y: 0.38 * r)
                )
            }
            path.addLine(to: CGPoint(x: r, y: 0))
            path.closeSubpath()

        case .topLeft:
            path.move(to: CGPoint(x: 0, y: r))
            path.addLine(to: CGPoint(x: 0, y: 0))
            if style == .circular {
                path.addArc(
                    center: CGPoint(x: r, y: 0),
                    radius: r,
                    startAngle: .pi,
                    endAngle: 0.5 * .pi,
                    clockwise: true
                )
            } else {
                path.addCurve(
                    to: CGPoint(x: r, y: r),
                    control1: CGPoint(x: 0, y: 0.62 * r),
                    control2: CGPoint(x: 0.38 * r, y: r)
                )
            }
            path.addLine(to: CGPoint(x: 0, y: r))
            path.closeSubpath()

        case .topRight:
            path.move(to: CGPoint(x: r, y: r))
            path.addLine(to: CGPoint(x: 0, y: 0))
            if style == .circular {
                path.addArc(
                    center: CGPoint(x: 0, y: 0),
                    radius: r,
                    startAngle: 0,
                    endAngle: 0.5 * .pi,
                    clockwise: false
                )
            } else {
                path.addCurve(
                    to: CGPoint(x: 0, y: r),
                    control1: CGPoint(x: r, y: 0.62 * r),
                    control2: CGPoint(x: 0.62 * r, y: r)
                )
            }
            path.addLine(to: CGPoint(x: r, y: r))
            path.closeSubpath()
        }

        shapeLayer.path = path
    }
}
