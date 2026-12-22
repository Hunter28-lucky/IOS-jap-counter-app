import SwiftUI

/// Dedicated Sound customisation screen with preview buttons, volume sliders,
/// singing bowl completion sound, and optional calm Om ambience.
public struct SoundSettingsView: View {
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
                    // Toggles
                    VStack(spacing: 0) {
                        Toggle(isOn: Binding(
                            get: { manager.settings.soundEffectsEnabled },
                            set: { val in manager.updateSettings { $0.soundEffectsEnabled = val } }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Counting Sound")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(JapTheme.primaryText(scheme))
                                Text("Subtle sound on every tap")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                            }
                        }
                        .tint(JapTheme.primaryPurple)
                        .padding(16)

                        Divider().background(JapTheme.lavender.opacity(0.12)).padding(.leading, 16)

                        Toggle(isOn: Binding(
                            get: { manager.settings.completionSoundEnabled },
                            set: { val in manager.updateSettings { $0.completionSoundEnabled = val } }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Completion Singing Bowl")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(JapTheme.primaryText(scheme))
                                Text("Resonant bowl chime when target is reached")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                            }
                        }
                        .tint(JapTheme.primaryPurple)
                        .padding(16)
                    }
                    .japGlassCard(cornerRadius: 18)

                    // Sound Volume
                    Text("Volume")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .padding(.leading, 4)

                    VStack(spacing: 10) {
                        HStack {
                            Image(systemName: "speaker.fill")
                                .foregroundStyle(JapTheme.secondaryText(scheme))
                            Slider(
                                value: Binding(
                                    get: { manager.settings.soundVolume },
                                    set: { val in manager.updateSettings { $0.soundVolume = val } }
                                ),
                                in: 0.0...1.0
                            )
                            .tint(JapTheme.primaryPurple)
                            Image(systemName: "speaker.wave.3.fill")
                                .foregroundStyle(JapTheme.lavender)
                        }
                        Text("\(Int((manager.settings.soundVolume * 100).rounded()))% · Mixes peacefully with other audio & respects Silent Mode")
                            .font(.system(size: 11))
                            .foregroundStyle(JapTheme.secondaryText(scheme))
                    }
                    .padding(16)
                    .japGlassCard(cornerRadius: 18)

                    // Select count sound
                    Text("Counting Sound Style")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .padding(.leading, 4)

                    VStack(spacing: 0) {
                        ForEach(Array(CountSound.allCases.enumerated()), id: \.element.id) { idx, sound in
                            let selected = manager.settings.selectedCountSound == sound
                            HStack(spacing: 12) {
                                Button {
                                    manager.updateSettings { $0.selectedCountSound = sound }
                                    manager.previewSound(sound)
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(sound.rawValue)
                                                .font(.system(size: 15, weight: .semibold))
                                                .foregroundStyle(JapTheme.primaryText(scheme))
                                            Text(sound.subtitle)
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
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)

                                if sound != .silent {
                                    Button {
                                        manager.previewSound(sound)
                                    } label: {
                                        Image(systemName: "play.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundStyle(JapTheme.lavender)
                                    }
                                    .buttonStyle(ScalePressButtonStyle())
                                    .accessibilityLabel("Preview \(sound.rawValue)")
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)

                            if idx < CountSound.allCases.count - 1 {
                                Divider().background(JapTheme.lavender.opacity(0.12)).padding(.leading, 16)
                            }
                        }
                    }
                    .japGlassCard(cornerRadius: 18)

                    // Completion sound preview
                    CounterActionButton(
                        title: "Preview Completion Singing Bowl",
                        systemImage: "bell.and.waves.left.and.right.fill"
                    ) {
                        manager.previewCompletionSound()
                    }

                    // Background ambience
                    Text("Background Ambience")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .padding(.leading, 4)

                    VStack(spacing: 14) {
                        Toggle(isOn: Binding(
                            get: { manager.settings.backgroundAmbienceEnabled },
                            set: { val in manager.updateSettings { $0.backgroundAmbienceEnabled = val } }
                        )) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Soft Om Drone Ambience")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(JapTheme.primaryText(scheme))
                                Text("Gentle continuous 136 Hz meditative drone")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                            }
                        }
                        .tint(JapTheme.primaryPurple)

                        if manager.settings.backgroundAmbienceEnabled {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Ambience Level: \(Int((manager.settings.ambienceVolume * 100).rounded()))%")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                                Slider(
                                    value: Binding(
                                        get: { manager.settings.ambienceVolume },
                                        set: { val in manager.updateSettings { $0.ambienceVolume = val } }
                                    ),
                                    in: 0.05...0.85
                                )
                                .tint(JapTheme.primaryPurple)
                            }
                        }
                    }
                    .padding(16)
                    .japGlassCard(cornerRadius: 18)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
            }
        }
        .navigationTitle("Sound Settings")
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
}
