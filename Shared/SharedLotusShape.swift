import SwiftUI

/// High-craft symmetrical lotus silhouette matching the app's hero & blooming lotus.
/// Shared by the top-left header, History, Tab Bar, Dynamic Island, and Lock Screen.
public struct LotusShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        let cx = w * 0.5
        let baseY = h * 0.94

        // Center crown petal
        path.move(to: CGPoint(x: cx, y: h * 0.04))
        path.addCurve(
            to: CGPoint(x: cx, y: baseY),
            control1: CGPoint(x: cx + w * 0.24, y: h * 0.28),
            control2: CGPoint(x: cx + w * 0.16, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: cx, y: h * 0.04),
            control1: CGPoint(x: cx - w * 0.16, y: h * 0.78),
            control2: CGPoint(x: cx - w * 0.24, y: h * 0.28)
        )
        path.closeSubpath()

        // Inner left petal
        path.move(to: CGPoint(x: cx - w * 0.28, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: cx - w * 0.03, y: baseY),
            control1: CGPoint(x: cx - w * 0.06, y: h * 0.36),
            control2: CGPoint(x: cx - w * 0.02, y: h * 0.78)
        )
        path.addCurve(
            to: CGPoint(x: cx - w * 0.28, y: h * 0.22),
            control1: CGPoint(x: cx - w * 0.28, y: h * 0.84),
            control2: CGPoint(x: cx - w * 0.36, y: h * 0.44)
        )
        path.closeSubpath()

        // Inner right petal
        path.move(to: CGPoint(x: cx + w * 0.28, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: cx + w * 0.28, y: h * 0.22),
            control1: CGPoint(x: cx + w * 0.36, y: h * 0.44),
            control2: CGPoint(x: cx + w * 0.28, y: h * 0.84)
        )
        path.move(to: CGPoint(x: cx + w * 0.28, y: h * 0.22))
        path.addCurve(
            to: CGPoint(x: cx + w * 0.03, y: baseY),
            control1: CGPoint(x: cx + w * 0.36, y: h * 0.44),
            control2: CGPoint(x: cx + w * 0.28, y: h * 0.84)
        )
        path.addCurve(
            to: CGPoint(x: cx + w * 0.28, y: h * 0.22),
            control1: CGPoint(x: cx + w * 0.02, y: h * 0.78),
            control2: CGPoint(x: cx + w * 0.06, y: h * 0.36)
        )
        path.closeSubpath()

        // Outer left petal
        path.move(to: CGPoint(x: cx - w * 0.49, y: h * 0.56))
        path.addCurve(
            to: CGPoint(x: cx - w * 0.07, y: baseY),
            control1: CGPoint(x: cx - w * 0.30, y: h * 0.50),
            control2: CGPoint(x: cx - w * 0.14, y: h * 0.74)
        )
        path.addCurve(
            to: CGPoint(x: cx - w * 0.49, y: h * 0.56),
            control1: CGPoint(x: cx - w * 0.26, y: h * 0.96),
            control2: CGPoint(x: cx - w * 0.40, y: h * 0.82)
        )
        path.closeSubpath()

        // Outer right petal
        path.move(to: CGPoint(x: cx + w * 0.49, y: h * 0.56))
        path.addCurve(
            to: CGPoint(x: cx + w * 0.07, y: baseY),
            control1: CGPoint(x: cx + w * 0.40, y: h * 0.82),
            control2: CGPoint(x: cx + w * 0.26, y: h * 0.96)
        )
        path.addCurve(
            to: CGPoint(x: cx + w * 0.49, y: h * 0.56),
            control1: CGPoint(x: cx + w * 0.14, y: h * 0.74),
            control2: CGPoint(x: cx + w * 0.30, y: h * 0.50)
        )
        path.closeSubpath()

        return path
    }
}

/// Multi-layered luminous lotus emblem matching our full hero/blooming lotus artwork.
/// Scales cleanly from 16pt (Dynamic Island minimal) up to 72pt+ (About screen).
public struct SharedLotusMark: View {
    public var size: CGFloat
    public var tintColor: Color?

    public init(size: CGFloat = 24, tintColor: Color? = nil) {
        self.size = size
        self.tintColor = tintColor
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            if let tintColor {
                LotusShape()
                    .fill(tintColor)
                    .frame(width: size, height: size * 0.70)
            } else {
                // Layer 1: Outer deep electric-violet wings
                petal(w: size * 0.34, h: size * 0.56, angle: -64, colors: [Color(red: 0.753, green: 0.518, blue: 0.988), Color(red: 0.486, green: 0.227, blue: 0.929)])
                petal(w: size * 0.34, h: size * 0.56, angle: 64, colors: [Color(red: 0.753, green: 0.518, blue: 0.988), Color(red: 0.486, green: 0.227, blue: 0.929)])

                // Layer 2: Middle luminous lavender petals
                petal(w: size * 0.33, h: size * 0.64, angle: -34, colors: [Color(red: 0.914, green: 0.835, blue: 1.0), Color(red: 0.659, green: 0.333, blue: 0.969)])
                petal(w: size * 0.33, h: size * 0.64, angle: 34, colors: [Color(red: 0.914, green: 0.835, blue: 1.0), Color(red: 0.659, green: 0.333, blue: 0.969)])

                // Layer 3: Radiant white-pearl center crown petal
                petal(w: size * 0.34, h: size * 0.70, angle: 0, colors: [Color.white, Color(red: 0.961, green: 0.816, blue: 0.996), Color(red: 0.659, green: 0.333, blue: 0.969)])
                    .shadow(color: Color(red: 0.847, green: 0.706, blue: 0.996).opacity(0.65), radius: max(1.5, size * 0.08))

                // Subtle warm luminous core dot
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white,
                                Color(red: 0.996, green: 0.941, blue: 0.541).opacity(0.75),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: size * 0.16
                        )
                    )
                    .frame(width: size * 0.30, height: size * 0.18)
                    .offset(y: -size * 0.06)
            }
        }
        .frame(width: size, height: size * 0.74, alignment: .bottom)
    }

    private func petal(w: CGFloat, h: CGFloat, angle: Double, colors: [Color]) -> some View {
        SharedSinglePetalShape()
            .fill(LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom))
            .overlay(
                SharedSinglePetalShape()
                    .stroke(Color.white.opacity(0.45), lineWidth: max(0.4, size * 0.02))
            )
            .frame(width: w, height: h)
            .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: 0.94))
    }
}

private struct SharedSinglePetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.5, y: 0))
        p.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.98),
            control1: CGPoint(x: w * 1.12, y: h * 0.30),
            control2: CGPoint(x: w * 0.92, y: h * 0.86)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.5, y: 0),
            control1: CGPoint(x: w * 0.08, y: h * 0.86),
            control2: CGPoint(x: -w * 0.12, y: h * 0.30)
        )
        p.closeSubpath()
        return p
    }
}
