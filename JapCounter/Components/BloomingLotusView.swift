import SwiftUI

/// Multi-layered procedural blooming lotus animation for the completion screen.
/// Starts as a luminous closed violet bud and smoothly unfolds outer, middle, and
/// inner translucent petals to reveal a warm glowing golden core over water ripples.
public struct BloomingLotusView: View {
    public var bloom: CGFloat
    public var rippleProgress: CGFloat

    public init(bloom: CGFloat, rippleProgress: CGFloat) {
        self.bloom = bloom
        self.rippleProgress = rippleProgress
    }

    // Smooth sub-phase curves derived from overall bloom (0...1)
    private var outerOpen: CGFloat { easeOutCubic(segment(bloom, from: 0.05, to: 0.72)) }
    private var midOpen: CGFloat { easeOutCubic(segment(bloom, from: 0.22, to: 0.85)) }
    private var innerOpen: CGFloat { easeOutCubic(segment(bloom, from: 0.40, to: 0.96)) }
    private var coreGlow: CGFloat { easeOutCubic(segment(bloom, from: 0.45, to: 1.0)) }

    public var body: some View {
        ZStack {
            // Soft ambient aura radiating behind the blossom
            RadialGradient(
                colors: [
                    Color(hex: 0xE879F9).opacity(0.32 * coreGlow + 0.14),
                    JapTheme.primaryPurple.opacity(0.24 * outerOpen + 0.08),
                    Color.clear
                ],
                center: UnitPoint(x: 0.5, y: 0.56),
                startRadius: 8,
                endRadius: 155
            )
            .frame(width: 310, height: 220)

            // Delicate upward light rays as the core opens
            LightRaysLayer(opacity: Double(coreGlow) * 0.48, scale: 0.75 + coreGlow * 0.35)
                .frame(width: 260, height: 180)
                .offset(y: -38)

            // Expanding concentric water ripples beneath the lotus
            WaterRipplesLayer(progress: rippleProgress, coreGlow: coreGlow)
                .frame(width: 300, height: 76)
                .offset(y: 44)

            // Warm golden-violet reflection shimmer on the water directly beneath
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: 0xFCD34D).opacity(0.36 * coreGlow),
                            JapTheme.brightPurple.opacity(0.32 * outerOpen),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 2,
                        endRadius: 92
                    )
                )
                .frame(width: 196, height: 34)
                .offset(y: 52)
                .scaleEffect(x: 0.65 + outerOpen * 0.45, y: 1.0)

            // Soft mirrored petal reflection in the water
            LotusPetalCluster(
                outerOpen: outerOpen,
                midOpen: midOpen,
                innerOpen: innerOpen,
                coreGlow: 0
            )
            .scaleEffect(x: 0.96, y: -0.34, anchor: .bottom)
            .opacity(Double(0.18 + outerOpen * 0.16))
            .offset(y: 66)
            .mask(
                LinearGradient(
                    colors: [Color.black, Color.black.opacity(0.3), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .blur(radius: 1.5)

            // Main luminous blooming lotus flower
            LotusPetalCluster(
                outerOpen: outerOpen,
                midOpen: midOpen,
                innerOpen: innerOpen,
                coreGlow: coreGlow
            )
            .scaleEffect(0.76 + outerOpen * 0.28, anchor: .bottom)
            .offset(y: 12 - outerOpen * 6)

            // Rising golden pollen sparkles when the flower opens
            CoreSparklesLayer(progress: coreGlow)
                .frame(width: 180, height: 140)
                .offset(y: -26)
        }
        .frame(height: 196)
        .drawingGroup(opaque: false)
        .accessibilityHidden(true)
    }

    private func segment(_ value: CGFloat, from start: CGFloat, to end: CGFloat) -> CGFloat {
        guard end > start else { return 1 }
        return min(1, max(0, (value - start) / (end - start)))
    }

    private func easeOutCubic(_ t: CGFloat) -> CGFloat {
        let inv = 1 - t
        return 1 - inv * inv * inv
    }
}

private struct LotusPetalCluster: View {
    let outerOpen: CGFloat
    let midOpen: CGFloat
    let innerOpen: CGFloat
    let coreGlow: CGFloat

    var body: some View {
        ZStack(alignment: .bottom) {
            // Back glow halo behind inner petals
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: 0xFEF08A).opacity(0.65 * coreGlow),
                            Color(hex: 0xF5D0FE).opacity(0.55 * coreGlow),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 2,
                        endRadius: 56
                    )
                )
                .frame(width: 112, height: 84)
                .offset(y: -12)

            // OUTER RING — wide dark-to-electric violet petals
            ForEach([-74.0, -56.0, -38.0, 38.0, 56.0, 74.0], id: \.self) { targetAngle in
                let angle = targetAngle * Double(0.18 + outerOpen * 0.82)
                SinglePetalView(
                    width: 48,
                    height: 92,
                    topColor: Color(hex: 0xC084FC),
                    midColor: Color(hex: 0x7C3AED),
                    bottomColor: Color(hex: 0x3B0764),
                    rimOpacity: 0.72
                )
                .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: 0.96))
                .opacity(Double(0.75 + outerOpen * 0.25))
            }

            // MIDDLE RING — lush glowing lavender petals
            ForEach([-46.0, -24.0, 0.0, 24.0, 46.0], id: \.self) { targetAngle in
                let angle = targetAngle * Double(0.14 + midOpen * 0.86)
                SinglePetalView(
                    width: 44,
                    height: 84,
                    topColor: Color(hex: 0xF5D0FE),
                    midColor: Color(hex: 0xA855F7),
                    bottomColor: Color(hex: 0x581C87),
                    rimOpacity: 0.88
                )
                .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: 0.96))
                .scaleEffect(0.86 + midOpen * 0.14, anchor: .bottom)
            }

            // Radiant golden stamen core emerging between middle & inner petals
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.white,
                                Color(hex: 0xFDE68A),
                                Color(hex: 0xF59E0B).opacity(0.65),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: 34
                        )
                    )
                    .frame(width: 68, height: 68)

                // Tiny golden filament dots
                ForEach(0..<11, id: \.self) { i in
                    let spread = Double(i - 5) * 4.2
                    let heightOff = -20.0 - Double(5 - abs(i - 5)) * 2.8
                    Circle()
                        .fill(Color(hex: 0xFEF9C3))
                        .frame(width: 3.2, height: 3.2)
                        .offset(x: spread * Double(0.4 + coreGlow * 0.7), y: heightOff * Double(0.6 + coreGlow * 0.4))
                        .shadow(color: Color(hex: 0xFBBF24), radius: 3)
                }
            }
            .offset(y: -8)
            .opacity(Double(coreGlow))
            .scaleEffect(0.45 + coreGlow * 0.65)

            // INNER RING — delicate luminous white-lavender front petals cupping the core
            ForEach([-28.0, 0.0, 28.0], id: \.self) { targetAngle in
                let angle = targetAngle * Double(0.10 + innerOpen * 0.90)
                let heightScale = targetAngle == 0.0 ? (0.86 + (1.0 - innerOpen) * 0.10) : 0.92
                SinglePetalView(
                    width: 40,
                    height: 66 * heightScale,
                    topColor: Color(hex: 0xFFFFFF),
                    midColor: Color(hex: 0xE9D5FF),
                    bottomColor: Color(hex: 0x9333EA),
                    rimOpacity: 0.95
                )
                .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0.5, y: 0.96))
                .opacity(Double(0.88 + 0.12 * (1 - innerOpen)))
                .offset(y: targetAngle == 0.0 ? (innerOpen * 6) : 2)
            }

            // Soft curved base sepal cupping the bottom of the lotus
            HStack(spacing: 0) {
                SinglePetalView(
                    width: 34,
                    height: 30,
                    topColor: Color(hex: 0xC084FC),
                    midColor: Color(hex: 0x6D28D9),
                    bottomColor: Color(hex: 0x2E1065),
                    rimOpacity: 0.55
                )
                .rotationEffect(.degrees(-66), anchor: .bottom)
                SinglePetalView(
                    width: 34,
                    height: 30,
                    topColor: Color(hex: 0xC084FC),
                    midColor: Color(hex: 0x6D28D9),
                    bottomColor: Color(hex: 0x2E1065),
                    rimOpacity: 0.55
                )
                .rotationEffect(.degrees(66), anchor: .bottom)
            }
            .offset(y: 4)
            .opacity(Double(0.5 + outerOpen * 0.45))
        }
        .frame(width: 240, height: 112, alignment: .bottom)
    }
}

private struct SinglePetalView: View {
    let width: CGFloat
    let height: CGFloat
    let topColor: Color
    let midColor: Color
    let bottomColor: Color
    let rimOpacity: Double

    var body: some View {
        ZStack {
            LotusSinglePetalShape()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: topColor.opacity(0.95), location: 0.0),
                            .init(color: midColor.opacity(0.86), location: 0.45),
                            .init(color: bottomColor.opacity(0.92), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Delicate inner luminous vein highlight
            LotusSinglePetalShape()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(rimOpacity),
                            JapTheme.lavender.opacity(rimOpacity * 0.55),
                            Color.clear
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.2
                )

            // Center ridge shimmer
            Path { p in
                p.move(to: CGPoint(x: width * 0.5, y: height * 0.14))
                p.addLine(to: CGPoint(x: width * 0.5, y: height * 0.88))
            }
            .stroke(
                LinearGradient(
                    colors: [Color.white.opacity(0.45), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 0.8
            )
        }
        .frame(width: width, height: height)
    }
}

private struct LotusSinglePetalShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.5, y: h * 0.0))
        p.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.98),
            control1: CGPoint(x: w * 1.12, y: h * 0.30),
            control2: CGPoint(x: w * 0.92, y: h * 0.86)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.5, y: h * 0.0),
            control1: CGPoint(x: w * 0.08, y: h * 0.86),
            control2: CGPoint(x: -w * 0.12, y: h * 0.30)
        )
        p.closeSubpath()
        return p
    }
}

private struct WaterRipplesLayer: View {
    let progress: CGFloat
    let coreGlow: CGFloat

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { index in
                let offset = CGFloat(index) * 0.24
                let local = min(1, max(0, (progress - offset) / (1 - offset)))
                Ellipse()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.clear,
                                JapTheme.lavender.opacity(Double(0.55 * (1 - local * 0.55))),
                                Color(hex: 0xFDE68A).opacity(Double(0.28 * coreGlow * (1 - local * 0.5))),
                                JapTheme.primaryPurple.opacity(Double(0.50 * (1 - local * 0.55))),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: index == 0 ? 1.8 : 1.2
                    )
                    .frame(
                        width: 110 + local * CGFloat(130 + index * 36),
                        height: 18 + local * CGFloat(28 + index * 10)
                    )
                    .opacity(Double(progress > offset ? (1.0 - local * 0.45) : 0))
            }
        }
    }
}

private struct LightRaysLayer: View {
    let opacity: Double
    let scale: CGFloat

    var body: some View {
        ZStack {
            ForEach([-42.0, -24.0, -8.0, 8.0, 24.0, 42.0], id: \.self) { angle in
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: 0xFEF9C3).opacity(0.32),
                                JapTheme.lavender.opacity(0.20),
                                Color.clear
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: angle == -8.0 || angle == 8.0 ? 8 : 4, height: 130)
                    .rotationEffect(.degrees(angle), anchor: .bottom)
            }
        }
        .scaleEffect(scale, anchor: .bottom)
        .opacity(opacity)
        .blur(radius: 3)
    }
}

private struct CoreSparklesLayer: View {
    let progress: CGFloat

    private let specs: [(x: CGFloat, y: CGFloat, size: CGFloat, gold: Bool)] = [
        (-48, 8, 4.5, false),
        (-28, -26, 3.5, true),
        (-10, -44, 4.0, true),
        (14, -36, 3.2, false),
        (34, -22, 4.2, true),
        (52, 6, 3.5, false),
        (0, -58, 3.0, true),
        (-62, -14, 3.0, false),
        (60, -18, 3.2, true)
    ]

    var body: some View {
        ZStack {
            ForEach(Array(specs.enumerated()), id: \.offset) { idx, s in
                let lift = CGFloat(14 + (idx % 3) * 10) * progress
                Circle()
                    .fill(s.gold ? Color(hex: 0xFEF08A) : Color(hex: 0xF5D0FE))
                    .frame(width: s.size, height: s.size)
                    .shadow(color: s.gold ? Color(hex: 0xFBBF24) : JapTheme.brightPurple, radius: 5)
                    .offset(x: s.x, y: s.y - lift)
                    .opacity(Double(progress * 0.9))
            }
        }
    }
}
