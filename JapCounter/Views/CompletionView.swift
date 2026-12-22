import SwiftUI

/// Dedicated round completion screen matching screen 2 of the reference image,
/// enhanced with a smooth, layered blooming lotus animation when the goal is completed.
public struct CompletionView: View {
    public let summary: CompletionSummary
    public let onContinue: () -> Void

    @State private var badgeAppeared = false
    @State private var bloomProgress: CGFloat = 0
    @State private var rippleProgress: CGFloat = 0
    @State private var textAppeared = false
    @State private var petalPhase: CGFloat = 0

    public init(summary: CompletionSummary, onContinue: @escaping () -> Void) {
        self.summary = summary
        self.onContinue = onContinue
    }

    public var body: some View {
        ZStack {
            Color(hex: 0x080711)
                .ignoresSafeArea()

            // Subtle atmospheric dark violet backdrop (softly darkened so the blooming lotus shines)
            RadialGradient(
                colors: [
                    Color(hex: 0x241046).opacity(0.65),
                    Color(hex: 0x0D091D).opacity(0.92),
                    Color(hex: 0x080711)
                ],
                center: UnitPoint(x: 0.5, y: 0.44),
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()

            // Soft horizon reflection from the reference completion art blended beneath
            Image("LotusCompletion")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .ignoresSafeArea()
                .opacity(0.24)
                .blur(radius: 3)
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: .black.opacity(0.35), location: 0.45),
                            .init(color: .black, location: 0.72),
                            .init(color: .black.opacity(0.4), location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Subtle floating glowing petals & sparkles
            FloatingPetalsLayer(phase: petalPhase)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            VStack(spacing: 0) {
                Spacer(minLength: 44)

                // Large glowing purple checkmark ring
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    JapTheme.primaryPurple.opacity(0.45),
                                    JapTheme.deepPurple.opacity(0.18),
                                    Color.clear
                                ],
                                center: .center,
                                startRadius: 20,
                                endRadius: 92
                            )
                        )
                        .frame(width: 184, height: 184)

                    Circle()
                        .fill(Color(hex: 0x160D2E).opacity(0.80))
                        .frame(width: 112, height: 112)

                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color(hex: 0xF5D0FE), JapTheme.brightPurple, JapTheme.primaryPurple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                        .frame(width: 112, height: 112)
                        .shadow(color: JapTheme.brightPurple.opacity(0.85), radius: 14)

                    Image(systemName: "checkmark")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundStyle(Color.white)
                        .shadow(color: JapTheme.lavender.opacity(0.75), radius: 8)
                }
                .scaleEffect(badgeAppeared ? 1.0 : 0.62)
                .opacity(badgeAppeared ? 1.0 : 0.0)

                // Animated blooming lotus centerpiece (tap to replay bloom!)
                BloomingLotusView(bloom: bloomProgress, rippleProgress: rippleProgress)
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        playBloomSequence()
                    }
                    .accessibilityLabel("Blooming lotus animation. Double tap to replay.")

                VStack(spacing: 10) {
                    Text("\(summary.targetCount) Completed!")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 12)

                    Text("Great Job!")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.95))

                    Text("Keep chanting...\nStay Blessed.")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(JapTheme.lavender.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .padding(.top, 2)
                }
                .offset(y: textAppeared ? 0 : 18)
                .opacity(textAppeared ? 1.0 : 0.0)

                // Today's round summary glass card
                HStack(spacing: 0) {
                    VStack(spacing: 4) {
                        Text("\(summary.roundsToday)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .monospacedDigit()
                        Text(summary.roundsToday == 1 ? "Round" : "Rounds")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(JapTheme.secondaryTextDark)
                    }
                    .frame(maxWidth: .infinity)

                    Rectangle()
                        .fill(JapTheme.lavender.opacity(0.22))
                        .frame(width: 1, height: 48)

                    VStack(spacing: 4) {
                        Text("\(summary.totalToday)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .monospacedDigit()
                        Text("Total Today")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(JapTheme.secondaryTextDark)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color(hex: 0x151128).opacity(0.78))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(JapTheme.lavender.opacity(0.24), lineWidth: 1)
                )
                .padding(.horizontal, 26)
                .padding(.top, 22)
                .opacity(textAppeared ? 1.0 : 0.0)

                PrimaryGradientButton(title: "Continue", action: onContinue)
                    .padding(.horizontal, 26)
                    .padding(.top, 20)
                    .padding(.bottom, 34)
                    .opacity(textAppeared ? 1.0 : 0.0)
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            playBloomSequence()
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.18)) {
                badgeAppeared = true
            }
            withAnimation(.easeOut(duration: 0.65).delay(0.55)) {
                textAppeared = true
            }
        }
    }

    private func playBloomSequence() {
        bloomProgress = 0
        rippleProgress = 0
        petalPhase = 0

        // Unfurl lotus petals smoothly from closed bud to full golden bloom
        withAnimation(.timingCurve(0.22, 1.0, 0.36, 1.0, duration: 2.0)) {
            bloomProgress = 1.0
        }
        // Expanding water ripples beneath the blossom
        withAnimation(.easeOut(duration: 2.4)) {
            rippleProgress = 1.0
        }
        // Gentle drifting ambient petals & sparkles
        withAnimation(.easeInOut(duration: 3.4)) {
            petalPhase = 1.0
        }
    }
}

/// Finite gentle drifting petal sparkles (avoids battery-draining infinite timers).
private struct FloatingPetalsLayer: View {
    let phase: CGFloat

    private struct Particle: Identifiable {
        let id: Int
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let driftX: CGFloat
        let driftY: CGFloat
        let rotation: Double
        let isPetal: Bool
    }

    private let particles: [Particle] = [
        .init(id: 0, x: 0.14, y: 0.28, size: 12, driftX: 16, driftY: -36, rotation: -24, isPetal: true),
        .init(id: 1, x: 0.84, y: 0.24, size: 14, driftX: -14, driftY: -44, rotation: 32, isPetal: true),
        .init(id: 2, x: 0.20, y: 0.58, size: 16, driftX: -12, driftY: 28, rotation: -45, isPetal: true),
        .init(id: 3, x: 0.88, y: 0.54, size: 13, driftX: 10, driftY: -22, rotation: 18, isPetal: true),
        .init(id: 4, x: 0.12, y: 0.44, size: 5, driftX: 8, driftY: -32, rotation: 0, isPetal: false),
        .init(id: 5, x: 0.76, y: 0.41, size: 4, driftX: -10, driftY: -28, rotation: 0, isPetal: false),
        .init(id: 6, x: 0.31, y: 0.19, size: 4, driftX: 6, driftY: -18, rotation: 0, isPetal: false),
        .init(id: 7, x: 0.68, y: 0.63, size: 5, driftX: 9, driftY: 16, rotation: 0, isPetal: false),
        .init(id: 8, x: 0.90, y: 0.36, size: 11, driftX: -18, driftY: -25, rotation: 48, isPetal: true),
        .init(id: 9, x: 0.08, y: 0.66, size: 12, driftX: 14, driftY: -18, rotation: -12, isPetal: true)
    ]

    var body: some View {
        GeometryReader { geo in
            ForEach(particles) { p in
                Group {
                    if p.isPetal {
                        Ellipse()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xF5D0FE), JapTheme.primaryPurple],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: p.size, height: p.size * 0.52)
                            .rotationEffect(.degrees(p.rotation + Double(phase) * 28))
                            .shadow(color: JapTheme.brightPurple.opacity(0.7), radius: 5)
                    } else {
                        Circle()
                            .fill(Color(hex: 0xF5D0FE))
                            .frame(width: p.size, height: p.size)
                            .shadow(color: JapTheme.brightPurple, radius: 6)
                    }
                }
                .opacity(Double(0.35 + 0.55 * sin(Double(phase) * .pi)))
                .position(
                    x: geo.size.width * p.x + p.driftX * phase,
                    y: geo.size.height * p.y + p.driftY * phase
                )
            }
        }
    }
}
