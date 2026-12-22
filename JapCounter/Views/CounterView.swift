import SwiftUI

/// Primary Jap Counter screen closely matching screen 1 of the reference image.
public struct CounterView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme

    @State private var showResetConfirmation = false
    @State private var showTargetSheet = false
    @State private var showMantraSheet = false

    public init() {}

    public var body: some View {
        ZStack {
            // Atmospheric background
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            // Subtle top radial violet mist centered behind the lotus & ring
            if scheme == .dark {
                RadialGradient(
                    colors: [
                        JapTheme.primaryPurple.opacity(0.24),
                        JapTheme.deepPurple.opacity(0.08),
                        Color.clear
                    ],
                    center: UnitPoint(x: 0.5, y: 0.30),
                    startRadius: 12,
                    endRadius: 320
                )
                .ignoresSafeArea()
            }

            GeometryReader { geo in
                let isCompact = geo.size.height < 720
                let ringSize = min(geo.size.width * 0.76, isCompact ? 248 : 296)
                let heroHeight: CGFloat = isCompact ? 92 : 114

                VStack(spacing: 0) {
                    // Top header bar with comfortable breathing room below Dynamic Island
                    headerBar
                        .padding(.horizontal, 20)
                        .padding(.top, isCompact ? 14 : 22)

                    // Seamless lotus hero artwork (pre-feathered alpha + exact-fit elliptical mask)
                    ZStack {
                        if scheme == .dark {
                            Image("LotusHero")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .mask(
                                    EllipticalGradient(
                                        stops: [
                                            .init(color: .black, location: 0.0),
                                            .init(color: .black, location: 0.45),
                                            .init(color: .black.opacity(0.6), location: 0.72),
                                            .init(color: .clear, location: 0.96)
                                        ],
                                        center: .center,
                                        startRadiusFraction: 0.0,
                                        endRadiusFraction: 0.50
                                    )
                                )
                                .frame(height: heroHeight)
                                .blendMode(.screen)
                        } else {
                            LightModeLotusHero()
                                .frame(height: heroHeight)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .allowsHitTesting(false)
                    .padding(.top, isCompact ? 8 : 14)

                    // Clean centered mantra switcher pill + optional serene script
                    VStack(spacing: 6) {
                        Button {
                            showMantraSheet = true
                        } label: {
                            HStack(spacing: 6) {
                                Text(manager.selectedMantra.name)
                                    .font(.system(size: 12.5, weight: .medium))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                                    .lineLimit(1)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(JapTheme.brightPurple.opacity(0.85))
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(JapTheme.subtleFill(scheme))
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(JapTheme.lavender.opacity(scheme == .dark ? 0.14 : 0.22), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Current mantra: \(manager.selectedMantra.name). Tap to change.")

                        // Optional serene Devanagari / native mantra script
                        if manager.settings.showMantraScript,
                           let script = manager.selectedMantra.displayScript {
                            Text(script)
                                .font(.system(size: isCompact ? 13 : 14.5, weight: .medium))
                                .foregroundStyle(
                                    scheme == .dark
                                        ? JapTheme.lavender.opacity(0.82)
                                        : JapTheme.primaryPurple.opacity(0.85)
                                )
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .padding(.horizontal, 24)
                                .shadow(color: scheme == .dark ? JapTheme.primaryPurple.opacity(0.35) : .clear, radius: 6)
                        }
                    }
                    .padding(.top, isCompact ? 4 : 6)

                    Spacer(minLength: isCompact ? 8 : 14)

                    // Main large tappable circular progress counter (clean Round + Today integrated inside!)
                    CircularProgressView(
                        count: manager.currentCount,
                        target: manager.currentTarget,
                        progress: manager.completionFraction,
                        currentRound: manager.todayRounds + 1,
                        totalToday: manager.todayTotal,
                        milestonePulseID: manager.milestonePulseID,
                        ambientBreathingEnabled: manager.settings.ambientBreathingEnabled && manager.isAppActive,
                        onTap: { manager.increment() }
                    )
                    .frame(width: ringSize, height: ringSize)
                    .overlay(alignment: .bottom) {
                        if manager.settings.showSecondaryPlusButton {
                            Button {
                                manager.increment()
                            } label: {
                                Text("+1")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 7)
                                    .background(Capsule().fill(JapTheme.pillSelectedGradient))
                                    .shadow(color: JapTheme.primaryPurple.opacity(0.6), radius: 8)
                            }
                            .buttonStyle(ScalePressButtonStyle())
                            .offset(y: 18)
                        }
                    }

                    Spacer(minLength: manager.settings.showSecondaryPlusButton ? 26 : (isCompact ? 16 : 26))

                    // Two info cards: Remaining | % Complete
                    HStack(spacing: 12) {
                        CounterInfoCard(
                            valueText: "\(manager.remainingCount)",
                            label: "Remaining",
                            iconName: "clock.arrow.circlepath"
                        )
                        CounterInfoCard(
                            valueText: "\(manager.completionPercentage)%",
                            label: "Complete",
                            iconName: "chart.bar.fill",
                            showCurveAccent: true
                        )
                    }
                    .padding(.horizontal, 20)

                    // Undo and Reset buttons
                    HStack(spacing: 12) {
                        CounterActionButton(
                            title: "Undo",
                            systemImage: "arrow.uturn.backward",
                            isEnabled: manager.canUndo,
                            action: { manager.undo() }
                        )
                        .accessibilityLabel("Undo last count")

                        CounterActionButton(
                            title: "Reset",
                            systemImage: "arrow.clockwise",
                            isEnabled: manager.currentCount > 0,
                            action: { showResetConfirmation = true }
                        )
                        .accessibilityLabel("Reset current counter")
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, isCompact ? 12 : 18)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
        .confirmationDialog(
            "Reset Counter?",
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button("Reset to 0", role: .destructive) {
                manager.resetCurrentCounter()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This resets your current round count to 0. Your completed rounds and daily history will be kept safely.")
        }
        .sheet(isPresented: $showTargetSheet) {
            TargetSelectionView()
                .environmentObject(manager)
        }
        .sheet(isPresented: $showMantraSheet) {
            NavigationStack {
                MantraSelectionView(isPresentedModally: true)
                    .environmentObject(manager)
            }
            .preferredColorScheme(manager.preferredColorScheme)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            LotusGlyph(size: 30, glowing: true)

            VStack(alignment: .leading, spacing: 1) {
                Text("Jap Counter")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(JapTheme.primaryText(scheme))
                Text("Chant · Focus · Be Peaceful")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
            }

            Spacer()

            Button {
                showTargetSheet = true
            } label: {
                Image(systemName: "target")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(JapTheme.lavender)
                    .frame(width: 36, height: 36)
                    .background(
                        Circle().fill(JapTheme.subtleFill(scheme))
                    )
            }
            .buttonStyle(ScalePressButtonStyle())
            .accessibilityLabel("Select target count")

            Button {
                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                    manager.activeTab = .settings
                }
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [JapTheme.lavender, JapTheme.primaryPurple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 36, height: 36)
                    .shadow(color: JapTheme.primaryPurple.opacity(0.45), radius: 6)
            }
            .buttonStyle(ScalePressButtonStyle())
            .accessibilityLabel("Open settings")
        }
    }
}
