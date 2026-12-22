import SwiftUI
import QuartzCore

private struct TapRipple: Identifiable {
    let id = UUID()
    let point: CGPoint
    var progress: CGFloat = 0
}

/// Large glowing circular progress ring with instant full-area tap-to-count
/// and localized expanding ripple feedback matching the reference image.
public struct CircularProgressView: View {
    public let count: Int
    public let target: Int
    public let progress: Double
    public let currentRound: Int
    public let totalToday: Int
    public let milestonePulseID: Int
    public let ambientBreathingEnabled: Bool
    public let onTap: () -> Void

    @Environment(\.colorScheme) private var scheme
    @State private var ripples: [TapRipple] = []
    @State private var pulseScale: CGFloat = 1.0
    @State private var milestoneRingProgress: CGFloat = 0
    @State private var milestoneRingOpacity: Double = 0
    @State private var isBreathingOut = false
    @State private var lastTapEpoch: CFTimeInterval = 0

    public init(
        count: Int,
        target: Int,
        progress: Double,
        currentRound: Int = 1,
        totalToday: Int = 0,
        milestonePulseID: Int = 0,
        ambientBreathingEnabled: Bool = true,
        onTap: @escaping () -> Void
    ) {
        self.count = count
        self.target = target
        self.progress = progress
        self.currentRound = max(1, currentRound)
        self.totalToday = max(0, totalToday)
        self.milestonePulseID = milestonePulseID
        self.ambientBreathingEnabled = ambientBreathingEnabled
        self.onTap = onTap
    }

    public var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let lineWidth: CGFloat = side * 0.038
            let radius = (side - lineWidth * 2.2) / 2
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)

            ZStack {
                // Soft ambient radial glow behind the ring (subtle toggleable breathing pulse)
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                JapTheme.primaryPurple.opacity(scheme == .dark ? (ambientBreathingEnabled && isBreathingOut ? 0.36 : 0.24) : (ambientBreathingEnabled && isBreathingOut ? 0.20 : 0.12)),
                                JapTheme.deepPurple.opacity(scheme == .dark ? (ambientBreathingEnabled && isBreathingOut ? 0.14 : 0.08) : 0.04),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: radius * 0.62,
                            endRadius: radius * 1.36
                        )
                    )
                    .frame(width: side * 1.20, height: side * 1.20)
                    .scaleEffect(ambientBreathingEnabled && isBreathingOut ? 1.06 : 0.98)

                // Breathing milestone aura pulse (fires at 25%, 50%, 75% e.g. 27 / 54 / 81)
                if milestoneRingOpacity > 0.001 {
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color(hex: 0xF5D0FE), JapTheme.brightPurple, JapTheme.primaryPurple],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 6 * (1 - milestoneRingProgress * 0.55)
                        )
                        .frame(
                            width: radius * 2 + milestoneRingProgress * side * 0.28,
                            height: radius * 2 + milestoneRingProgress * side * 0.28
                        )
                        .opacity(milestoneRingOpacity)
                        .blur(radius: 4)
                        .allowsHitTesting(false)
                }

                // Dark inner sanctuary disc for crisp contrast over lotus reflections
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                scheme == .dark ? Color(hex: 0x0C0919).opacity(0.92) : Color.white.opacity(0.94),
                                scheme == .dark ? Color(hex: 0x110C26).opacity(0.84) : Color(hex: 0xF3EDFC).opacity(0.90)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: radius
                        )
                    )
                    .frame(width: radius * 2, height: radius * 2)

                // Background circular track
                Circle()
                    .stroke(
                        scheme == .dark ? Color(hex: 0x2B2246).opacity(0.85) : JapTheme.primaryPurple.opacity(0.18),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .frame(width: radius * 2, height: radius * 2)

                // Outer faint luminous aura under progress arc
                Circle()
                    .trim(from: 0, to: clampedProgress)
                    .stroke(
                        JapTheme.primaryPurple.opacity(scheme == .dark ? 0.55 : 0.28),
                        style: StrokeStyle(lineWidth: lineWidth * 2.1, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .blur(radius: 10)
                    .frame(width: radius * 2, height: radius * 2)

                // Crisp electric-violet/lavender progress ring
                Circle()
                    .trim(from: 0, to: clampedProgress)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: 0xF5D0FE),
                                JapTheme.brightPurple,
                                JapTheme.primaryPurple,
                                Color(hex: 0x7C3AED)
                            ],
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: radius * 2, height: radius * 2)
                    .shadow(color: JapTheme.brightPurple.opacity(0.75), radius: 6)

                // Glowing bead/orb at the progress endpoint
                if clampedProgress > 0.005 {
                    let angle = Angle.degrees(clampedProgress * 360.0 - 90.0)
                    let dotX = cos(angle.radians) * radius
                    let dotY = sin(angle.radians) * radius
                    ZStack {
                        Circle()
                            .fill(JapTheme.softPinkGlow.opacity(0.55))
                            .frame(width: lineWidth * 2.9, height: lineWidth * 2.9)
                            .blur(radius: 6)
                        Circle()
                            .fill(Color.white)
                            .frame(width: lineWidth * 1.15, height: lineWidth * 1.15)
                            .shadow(color: JapTheme.lavender, radius: 5)
                    }
                    .offset(x: dotX, y: dotY)
                }

                // Expanding touch ripples (clipped cleanly inside the circle so outer ring glow stays seamless)
                ZStack {
                    ForEach(ripples) { ripple in
                        ZStack {
                            Circle()
                                .stroke(
                                    JapTheme.lavender.opacity(Double(1 - ripple.progress) * 0.85),
                                    lineWidth: 2.5
                                )
                                .frame(
                                    width: 28 + ripple.progress * radius * 1.65,
                                    height: 28 + ripple.progress * radius * 1.65
                                )
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [
                                            Color.white.opacity(Double(1 - ripple.progress) * 0.55),
                                            JapTheme.brightPurple.opacity(Double(1 - ripple.progress) * 0.35),
                                            Color.clear
                                        ],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 30 + ripple.progress * 44
                                    )
                                )
                                .frame(
                                    width: 60 + ripple.progress * 88,
                                    height: 60 + ripple.progress * 88
                                )
                        }
                        .position(ripple.point)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .clipShape(Circle())
                .allowsHitTesting(false)

                // Central count readout with whisper-clean Round & Today indicators
                VStack(spacing: 2) {
                    Text("ROUND \(currentRound)")
                        .font(.system(size: max(9.5, side * 0.038), weight: .semibold))
                        .tracking(1.8)
                        .foregroundStyle(
                            scheme == .dark
                                ? JapTheme.lavender.opacity(0.68)
                                : JapTheme.primaryPurple.opacity(0.72)
                        )
                        .padding(.bottom, 2)

                    Text("\(count)")
                        .font(.system(size: fontSize(for: count, base: side * 0.255), weight: .bold, design: .rounded))
                        .foregroundStyle(JapTheme.primaryText(scheme))
                        .monospacedDigit()
                        .minimumScaleFactor(0.45)
                        .lineLimit(1)
                        .contentTransition(.numericText(countsDown: false))
                        .shadow(color: scheme == .dark ? JapTheme.brightPurple.opacity(0.28) : .clear, radius: 8)

                    Text("/ \(target)")
                        .font(.system(size: side * 0.080, weight: .medium, design: .rounded))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .monospacedDigit()

                    if totalToday > 0 {
                        Text("\(totalToday) today")
                            .font(.system(size: max(10, side * 0.042), weight: .medium, design: .rounded))
                            .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.70))
                            .monospacedDigit()
                            .padding(.top, 5)
                    }
                }
                .padding(.horizontal, side * 0.14)
                .scaleEffect(pulseScale)
                .allowsHitTesting(false)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Circle())
            // Instant touch-down recognition with exact location, zero double-count
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        let now = CACurrentMediaTime()
                        // Subtle 20ms anti-bounce prevents simultaneous gesture double-firing
                        guard now - lastTapEpoch > 0.02 else { return }
                        lastTapEpoch = now

                        // Trigger ripple from actual tap location (or default bottom-center)
                        let dist = hypot(value.location.x - center.x, value.location.y - center.y)
                        guard dist <= side * 0.54 else { return }

                        handleTap(at: value.location)
                    }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Jap Counter, \(count) of \(target)")
            .accessibilityHint("Double tap anywhere on the circle to add one count")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction {
                handleTap(at: center)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(.spring(response: 0.28, dampingFraction: 0.82), value: clampedProgress)
        .onAppear {
            updateBreathingState(enabled: ambientBreathingEnabled)
        }
        .onChange(of: ambientBreathingEnabled) { _, newValue in
            updateBreathingState(enabled: newValue)
        }
        .onChange(of: milestonePulseID) { _, newValue in
            guard newValue > 0 else { return }
            milestoneRingProgress = 0
            milestoneRingOpacity = 0.92
            withAnimation(.easeOut(duration: 0.95)) {
                milestoneRingProgress = 1.0
                milestoneRingOpacity = 0.0
            }
        }
    }

    private func updateBreathingState(enabled: Bool) {
        if enabled {
            isBreathingOut = false
            withAnimation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true)) {
                isBreathingOut = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.35)) {
                isBreathingOut = false
            }
        }
    }

    private var clampedProgress: CGFloat {
        CGFloat(min(1.0, max(0.0, progress)))
    }

    private func fontSize(for number: Int, base: CGFloat) -> CGFloat {
        if number >= 10000 { return base * 0.68 }
        if number >= 1000 { return base * 0.78 }
        if number >= 100 { return base * 0.90 }
        return base
    }

    private func handleTap(at point: CGPoint) {
        // Count immediately with zero animation latency
        onTap()

        // Gentle spring micro-bounce on number
        pulseScale = 1.045
        withAnimation(.spring(response: 0.22, dampingFraction: 0.62)) {
            pulseScale = 1.0
        }

        // Spawn expanding ripple
        let ripple = TapRipple(point: point, progress: 0)
        ripples.append(ripple)
        if ripples.count > 6 {
            ripples.removeFirst()
        }
        let id = ripple.id
        withAnimation(.easeOut(duration: 0.52)) {
            if let idx = ripples.firstIndex(where: { $0.id == id }) {
                ripples[idx].progress = 1.0
            }
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(560))
            ripples.removeAll { $0.id == id }
        }
    }
}
