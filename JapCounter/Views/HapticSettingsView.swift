import SwiftUI

/// Dedicated Haptic Feedback customisation screen using native CoreHaptics & UIKit generators.
public struct HapticSettingsView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        ZStack {
            JapTheme.screenBackgroundGradient(scheme)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Master toggle
                    VStack(spacing: 0) {
                        Toggle(isOn: Binding(
                            get: { manager.settings.hapticEnabled },
                            set: { val in manager.updateSettings { $0.hapticEnabled = val } }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Haptic Feedback")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(JapTheme.primaryText(scheme))
                                Text("Tactile vibration while chanting")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                            }
                        }
                        .tint(JapTheme.primaryPurple)
                        .padding(16)
                    }
                    .japGlassCard(cornerRadius: 18)

                    Group {
                        // Intensity
                        sectionLabel("Intensity")
                        HStack(spacing: 8) {
                            ForEach(HapticIntensity.allCases) { level in
                                let selected = manager.settings.hapticIntensity == level
                                Button {
                                    manager.updateSettings { $0.hapticIntensity = level }
                                    manager.testHaptic()
                                } label: {
                                    Text(level.rawValue)
                                        .font(.system(size: 14, weight: selected ? .semibold : .medium))
                                        .foregroundStyle(selected ? .white : JapTheme.primaryText(scheme))
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .fill(selected ? AnyShapeStyle(JapTheme.pillSelectedGradient) : AnyShapeStyle(JapTheme.subtleFill(scheme)))
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(6)
                        .japGlassCard(cornerRadius: 16)

                        Text("Actual vibration strength and sharpness depend on your iPhone's Taptic Engine hardware and iOS Settings.")
                            .font(.system(size: 12))
                            .foregroundStyle(JapTheme.secondaryText(scheme))
                            .padding(.horizontal, 4)

                        // Patterns
                        sectionLabel("Count Pattern")
                        VStack(spacing: 0) {
                            ForEach(Array(HapticPattern.allCases.enumerated()), id: \.element.id) { idx, pattern in
                                let selected = manager.settings.hapticPattern == pattern
                                Button {
                                    manager.updateSettings { $0.hapticPattern = pattern }
                                    manager.testHaptic()
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(pattern.rawValue)
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundStyle(JapTheme.primaryText(scheme))
                                            Text(pattern.descriptionText)
                                                .font(.system(size: 12))
                                                .foregroundStyle(JapTheme.secondaryText(scheme))
                                        }
                                        Spacer()
                                        if selected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundStyle(JapTheme.brightPurple)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if idx < HapticPattern.allCases.count - 1 {
                                    Divider().background(JapTheme.lavender.opacity(0.12)).padding(.leading, 16)
                                }
                            }
                        }
                        .japGlassCard(cornerRadius: 18)

                        // Custom pattern sliders
                        if manager.settings.hapticPattern == .custom {
                            sectionLabel("Custom Pattern Tuning")
                            VStack(spacing: 14) {
                                Stepper(value: Binding(
                                    get: { manager.settings.customPulseCount },
                                    set: { val in manager.updateSettings { $0.customPulseCount = val } }
                                ), in: 1...4) {
                                    Text("Pulses per tap: \(manager.settings.customPulseCount)")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(JapTheme.primaryText(scheme))
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Sharpness: \(Int((manager.settings.customSharpness * 100).rounded()))%")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(JapTheme.secondaryText(scheme))
                                    Slider(
                                        value: Binding(
                                            get: { manager.settings.customSharpness },
                                            set: { val in manager.updateSettings { $0.customSharpness = val } }
                                        ),
                                        in: 0.1...1.0
                                    )
                                    .tint(JapTheme.primaryPurple)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Pulse Gap: \(Int(manager.settings.customPulseGapMs.rounded())) ms")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(JapTheme.secondaryText(scheme))
                                    Slider(
                                        value: Binding(
                                            get: { manager.settings.customPulseGapMs },
                                            set: { val in manager.updateSettings { $0.customPulseGapMs = val } }
                                        ),
                                        in: 50...240,
                                        step: 10
                                    )
                                    .tint(JapTheme.primaryPurple)
                                }
                            }
                            .padding(16)
                            .japGlassCard(cornerRadius: 18)
                        }

                        // Frequency
                        sectionLabel("Haptic Frequency")
                        VStack(spacing: 0) {
                            ForEach(Array(HapticFrequency.allCases.enumerated()), id: \.element.id) { idx, freq in
                                let selected = manager.settings.hapticFrequency == freq
                                Button {
                                    manager.updateSettings { $0.hapticFrequency = freq }
                                } label: {
                                    HStack {
                                        Text(freq.rawValue)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(JapTheme.primaryText(scheme))
                                        Spacer()
                                        if selected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundStyle(JapTheme.brightPurple)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 13)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if idx < HapticFrequency.allCases.count - 1 {
                                    Divider().background(JapTheme.lavender.opacity(0.12)).padding(.leading, 16)
                                }
                            }
                        }
                        .japGlassCard(cornerRadius: 18)

                        // Completion Haptic
                        sectionLabel("Completion Haptic")
                        VStack(spacing: 0) {
                            ForEach(Array(CompletionHapticPattern.allCases.enumerated()), id: \.element.id) { idx, comp in
                                let selected = manager.settings.completionHapticPattern == comp
                                Button {
                                    manager.updateSettings { $0.completionHapticPattern = comp }
                                    manager.testCompletionHaptic()
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(comp.rawValue)
                                                .font(.system(size: 15, weight: .medium))
                                                .foregroundStyle(JapTheme.primaryText(scheme))
                                            Text(comp.descriptionText)
                                                .font(.system(size: 12))
                                                .foregroundStyle(JapTheme.secondaryText(scheme))
                                        }
                                        Spacer()
                                        if selected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundStyle(JapTheme.brightPurple)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if idx < CompletionHapticPattern.allCases.count - 1 {
                                    Divider().background(JapTheme.lavender.opacity(0.12)).padding(.leading, 16)
                                }
                            }
                        }
                        .japGlassCard(cornerRadius: 18)

                        // Test buttons
                        HStack(spacing: 12) {
                            PrimaryGradientButton(title: "Test Haptic") {
                                manager.testHaptic()
                            }
                            CounterActionButton(title: "Test Finish", systemImage: "sparkles") {
                                manager.testCompletionHaptic()
                            }
                        }
                        .padding(.top, 4)

                        if !manager.hapticManager.isHardwareSupported {
                            Text("Note: This device or simulator does not report CoreHaptics hardware support.")
                                .font(.system(size: 12))
                                .foregroundStyle(JapTheme.warmGold)
                                .padding(.horizontal, 4)
                        }
                    }
                    .disabled(!manager.settings.hapticEnabled)
                    .opacity(manager.settings.hapticEnabled ? 1.0 : 0.45)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
        }
        .navigationTitle("Haptic Feedback")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(JapTheme.secondaryText(scheme))
            .padding(.leading, 4)
    }
}
