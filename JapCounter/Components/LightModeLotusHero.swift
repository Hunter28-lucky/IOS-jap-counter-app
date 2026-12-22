import SwiftUI

/// Serene Light Mode lotus hero over calm pearl-lavender water ripples.
/// Matches the exact palette (#F6F4FB) with zero visible edges or borders.
public struct LightModeLotusHero: View {
    public init() {}

    public var body: some View {
        ZStack {
            // Soft ambient lilac bloom
            EllipticalGradient(
                colors: [
                    Color(hex: 0xC084FC).opacity(0.28),
                    Color(hex: 0xE9D5FF).opacity(0.22),
                    Color.clear
                ],
                center: UnitPoint(x: 0.5, y: 0.56),
                startRadiusFraction: 0.0,
                endRadiusFraction: 0.52
            )
            .frame(width: 260, height: 118)

            // Concentric pale lavender water ripples
            ForEach(0..<3, id: \.self) { i in
                Ellipse()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color(hex: 0xA855F7).opacity(0.28 - Double(i) * 0.07),
                                Color(hex: 0xC084FC).opacity(0.32 - Double(i) * 0.08),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: i == 0 ? 1.4 : 1.0
                    )
                    .frame(width: CGFloat(126 + i * 44), height: CGFloat(22 + i * 10))
                    .offset(y: 28)
            }

            // Soft mirrored lotus reflection
            LightLotusPetals()
                .scaleEffect(x: 0.92, y: -0.32, anchor: .bottom)
                .opacity(0.22)
                .offset(y: 36)
                .mask(
                    LinearGradient(
                        colors: [.black, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Crisp translucent lilac-pearl blossom
            LightLotusPetals()
                .offset(y: 2)
        }
        .frame(height: 118)
        .drawingGroup(opaque: false)
        .accessibilityHidden(true)
    }
}

private struct LightLotusPetals: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            ForEach([-66.0, -44.0, -22.0, 22.0, 44.0, 66.0], id: \.self) { angle in
                LightPetalShape()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.95),
                                Color(hex: 0xD8B4FE).opacity(0.88),
                                Color(hex: 0x9333EA).opacity(0.75)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        LightPetalShape()
                            .stroke(Color(hex: 0xA855F7).opacity(0.35), lineWidth: 0.8)
                    )
                    .frame(width: 34, height: 64)
                    .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: 0.96))
            }

            // Center upright pearl-lavender petal
            LightPetalShape()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color(hex: 0xF3E8FF),
                            Color(hex: 0xA855F7).opacity(0.88)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    LightPetalShape()
                        .stroke(Color.white.opacity(0.9), lineWidth: 1)
                )
                .frame(width: 32, height: 68)
                .shadow(color: Color(hex: 0xA855F7).opacity(0.28), radius: 6, y: 2)

            // Warm soft gold inner core hint
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(hex: 0xFEF08A), Color(hex: 0xF59E0B).opacity(0.35), .clear],
                        center: .center,
                        startRadius: 1,
                        endRadius: 16
                    )
                )
                .frame(width: 32, height: 18)
                .offset(y: -12)
                .opacity(0.75)
        }
        .frame(width: 170, height: 74, alignment: .bottom)
    }
}

private struct LightPetalShape: Shape {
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
