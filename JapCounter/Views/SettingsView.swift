import SwiftUI
import UIKit

/// Settings screen closely matching screen 4 of the reference image,
/// plus complete Advanced Settings for Haptics, Sound, Data Management, and About.
public struct SettingsView: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.colorScheme) private var scheme

    @State private var showTargetModal = false
    @State private var showReminderSheet = false
    @State private var showResetStatsAlert = false
    @State private var showShareSheet = false
    @State private var exportURL: URL? = nil
    @State private var showAboutSheet = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ZStack {
                JapTheme.screenBackgroundGradient(scheme)
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        HStack {
                            Text("Settings")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                            Spacer()
                        }
                        .padding(.top, 6)

                        // Prayer Settings
                        settingsSection(title: "Prayer Settings", icon: "sparkles") {
                            settingsNavRow(
                                icon: "target",
                                iconColor: JapTheme.warmGold,
                                title: "Target Count",
                                value: "\(manager.currentTarget)"
                            ) {
                                showTargetModal = true
                            }

                            rowDivider

                            NavigationLink {
                                MantraSelectionView()
                                    .environmentObject(manager)
                            } label: {
                                settingsNavLabel(
                                    icon: "camera.macro",
                                    iconColor: JapTheme.brightPurple,
                                    title: "Mantra / Prayer",
                                    value: manager.selectedMantra.name
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        // Features
                        settingsSection(title: "Features", icon: "wand.and.stars") {
                            settingsToggleRow(
                                icon: "sun.max.fill",
                                iconColor: JapTheme.warmGold,
                                title: "Keep Screen Awake",
                                isOn: Binding(
                                    get: { manager.settings.keepScreenAwake },
                                    set: { val in manager.updateSettings { $0.keepScreenAwake = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "speaker.wave.2.fill",
                                iconColor: JapTheme.warmGold,
                                title: "Sound Effects",
                                isOn: Binding(
                                    get: { manager.settings.soundEffectsEnabled },
                                    set: { val in manager.updateSettings { $0.soundEffectsEnabled = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "iphone.radiowaves.left.and.right",
                                iconColor: JapTheme.warmGold,
                                title: "Haptic Feedback",
                                isOn: Binding(
                                    get: { manager.settings.hapticEnabled },
                                    set: { val in manager.updateSettings { $0.hapticEnabled = val } }
                                )
                            )
                        }

                        // Appearance
                        settingsSection(title: "Appearance", icon: "paintbrush.fill") {
                            HStack(spacing: 12) {
                                Image(systemName: "moon.fill")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(JapTheme.warmGold)
                                    .frame(width: 24)

                                Text("Dark Mode")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(JapTheme.primaryText(scheme))

                                Spacer(minLength: 8)

                                HStack(spacing: 3) {
                                    ForEach(AppAppearance.allCases) { mode in
                                        let selected = manager.settings.appearance == mode
                                        Button {
                                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                                manager.updateSettings { $0.appearance = mode }
                                            }
                                        } label: {
                                            Text(mode.rawValue)
                                                .font(.system(size: 12, weight: selected ? .semibold : .medium))
                                                .foregroundStyle(selected ? .white : JapTheme.secondaryText(scheme))
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 6)
                                                .background(
                                                    Group {
                                                        if selected {
                                                            Capsule().fill(JapTheme.pillSelectedGradient)
                                                        }
                                                    }
                                                )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(3)
                                .background(
                                    Capsule()
                                        .fill(JapTheme.subtleFill(scheme))
                                )
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }

                        // Reminder
                        settingsSection(title: "Reminder", icon: "bell.badge.fill") {
                            settingsNavRow(
                                icon: "bell.fill",
                                iconColor: JapTheme.warmGold,
                                title: "Daily Reminder",
                                value: manager.settings.dailyReminderEnabled
                                    ? manager.settings.formattedReminderTime
                                    : "Off"
                            ) {
                                showReminderSheet = true
                            }
                        }

                        // Advanced Settings
                        settingsSection(title: "Advanced Settings", icon: "slider.horizontal.3") {
                            NavigationLink {
                                HapticSettingsView()
                                    .environmentObject(manager)
                            } label: {
                                settingsNavLabel(
                                    icon: "waveform.path.ecg",
                                    iconColor: JapTheme.brightPurple,
                                    title: "Haptic Customisation",
                                    value: manager.settings.hapticPattern.rawValue
                                )
                            }
                            .buttonStyle(.plain)

                            rowDivider

                            NavigationLink {
                                SoundSettingsView()
                                    .environmentObject(manager)
                            } label: {
                                settingsNavLabel(
                                    icon: "music.note",
                                    iconColor: JapTheme.lavender,
                                    title: "Sound Customisation",
                                    value: manager.settings.selectedCountSound.rawValue
                                )
                            }
                            .buttonStyle(.plain)

                            rowDivider

                            settingsToggleRow(
                                icon: "plus.circle.fill",
                                iconColor: JapTheme.brightPurple,
                                title: "Show Secondary +1 Button",
                                isOn: Binding(
                                    get: { manager.settings.showSecondaryPlusButton },
                                    set: { val in manager.updateSettings { $0.showSecondaryPlusButton = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "character.book.closed.fill",
                                iconColor: JapTheme.lavender,
                                title: "Show Mantra Script",
                                isOn: Binding(
                                    get: { manager.settings.showMantraScript },
                                    set: { val in manager.updateSettings { $0.showMantraScript = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "circle.dotted.circle",
                                iconColor: JapTheme.brightPurple,
                                title: "Milestone Glow (27 / 54 / 81)",
                                isOn: Binding(
                                    get: { manager.settings.milestoneFeedbackEnabled },
                                    set: { val in manager.updateSettings { $0.milestoneFeedbackEnabled = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "wind",
                                iconColor: JapTheme.lavender,
                                title: "Ambient Ring Breathing Glow",
                                isOn: Binding(
                                    get: { manager.settings.ambientBreathingEnabled },
                                    set: { val in manager.updateSettings { $0.ambientBreathingEnabled = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "platter.filled.top.iphone",
                                iconColor: JapTheme.warmGold,
                                title: "Dynamic Island Live Activity",
                                isOn: Binding(
                                    get: { manager.settings.liveActivityEnabled },
                                    set: { val in manager.updateSettings { $0.liveActivityEnabled = val } }
                                )
                            )

                            rowDivider

                            settingsToggleRow(
                                icon: "wifi",
                                iconColor: manager.companionEnabled ? JapTheme.successGreen : JapTheme.lavender,
                                title: "Wi-Fi Companion (Mac Browser)",
                                isOn: Binding(
                                    get: { manager.companionEnabled },
                                    set: { val in manager.companionEnabled = val }
                                )
                            )

                            if manager.companionEnabled, let url = manager.companionURL {
                                HStack(spacing: 8) {
                                    Text("Open in Mac Safari:")
                                        .font(.system(size: 12))
                                        .foregroundStyle(JapTheme.secondaryText(scheme))
                                    Text(url)
                                        .font(.system(size: 12.5, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(JapTheme.lavender)
                                        .textSelection(.enabled)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.bottom, 12)
                                .padding(.top, -2)
                            }

                            rowDivider

                            settingsNavRow(
                                icon: "square.and.arrow.up",
                                iconColor: JapTheme.lavender,
                                title: "Export Backup Data",
                                value: "JSON"
                            ) {
                                prepareExport()
                            }

                            rowDivider

                            settingsNavRow(
                                icon: "trash.fill",
                                iconColor: Color(hex: 0xF87171),
                                title: "Reset Statistics",
                                value: ""
                            ) {
                                showResetStatsAlert = true
                            }

                            rowDivider

                            settingsNavRow(
                                icon: "info.circle.fill",
                                iconColor: JapTheme.secondaryText(scheme),
                                title: "About Jap Counter",
                                value: "v\(appVersion)"
                            ) {
                                showAboutSheet = true
                            }
                        }

                        // Creator credit (only shown on Settings & About)
                        VStack(spacing: 4) {
                            Text("MADE BY")
                                .font(.system(size: 9.5, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(JapTheme.brightPurple.opacity(0.75))
                            Text("Harsh Bardhan Kumar (Krish Yogi)")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(JapTheme.secondaryText(scheme))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)
                        .padding(.bottom, 4)
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 26)
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showTargetModal) {
            TargetSelectionView()
                .environmentObject(manager)
        }
        .sheet(isPresented: $showReminderSheet) {
            ReminderSheet()
                .environmentObject(manager)
        }
        .sheet(isPresented: $showAboutSheet) {
            AboutAppSheet(version: appVersion)
        }
        .sheet(isPresented: $showShareSheet) {
            if let exportURL {
                ShareSheet(items: [exportURL])
            }
        }
        .alert("Reset All Statistics?", isPresented: $showResetStatsAlert) {
            Button("Reset Everything", role: .destructive) {
                manager.resetAllStatistics()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently clears all saved daily counts, completed rounds, and streaks. Your custom mantras and preferences remain intact.")
        }
    }

    private var appVersion: String {
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return short
    }

    private func prepareExport() {
        guard let data = manager.exportDataJSON() else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("JapCounterBackup.json")
        try? data.write(to: url, options: .atomic)
        exportURL = url
        showShareSheet = true
    }

    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(JapTheme.brightPurple)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
            }
            .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .japGlassCard(cornerRadius: 18, borderOpacity: 0.16)
        }
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(JapTheme.lavender.opacity(scheme == .dark ? 0.10 : 0.16))
            .frame(height: 1)
            .padding(.leading, 52)
    }

    private func settingsNavRow(
        icon: String,
        iconColor: Color,
        title: String,
        value: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            settingsNavLabel(icon: icon, iconColor: iconColor, title: title, value: value)
        }
        .buttonStyle(.plain)
    }

    private func settingsNavLabel(
        icon: String,
        iconColor: Color,
        title: String,
        value: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(JapTheme.primaryText(scheme))

            Spacer(minLength: 8)

            if !value.isEmpty {
                Text(value)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(JapTheme.secondaryText(scheme))
                    .lineLimit(1)
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(JapTheme.secondaryText(scheme).opacity(0.6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 15)
        .contentShape(Rectangle())
    }

    private func settingsToggleRow(
        icon: String,
        iconColor: Color,
        title: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 24)

            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(JapTheme.primaryText(scheme))

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(JapTheme.primaryPurple)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
    }
}

private struct ReminderSheet: View {
    @EnvironmentObject private var manager: CounterManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    @State private var enabled: Bool = false
    @State private var selectedTime: Date = Date()
    @State private var permissionDenied = false
    @State private var isSaving = false

    var body: some View {
        NavigationStack {
            ZStack {
                JapTheme.screenBackgroundGradient(scheme).ignoresSafeArea()

                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        Toggle(isOn: $enabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Enable Daily Reminder")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(JapTheme.primaryText(scheme))
                                Text("Receive a gentle daily notification to chant")
                                    .font(.system(size: 12))
                                    .foregroundStyle(JapTheme.secondaryText(scheme))
                            }
                        }
                        .tint(JapTheme.primaryPurple)
                    }
                    .padding(16)
                    .japGlassCard(cornerRadius: 18)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Reminder Time")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(JapTheme.secondaryText(scheme))

                        DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                            .frame(maxWidth: .infinity)
                            .disabled(!enabled)
                            .opacity(enabled ? 1 : 0.45)
                    }
                    .padding(16)
                    .japGlassCard(cornerRadius: 18)

                    if permissionDenied {
                        HStack(spacing: 10) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(JapTheme.warmGold)
                            Text("Notifications are disabled in iOS Settings.")
                                .font(.system(size: 13))
                                .foregroundStyle(JapTheme.primaryText(scheme))
                            Spacer()
                            Button("Open") {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            }
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(JapTheme.lavender)
                        }
                        .padding(14)
                        .japGlassCard(cornerRadius: 14)
                    }

                    Spacer()

                    PrimaryGradientButton(title: isSaving ? "Saving..." : "Save Reminder", isEnabled: !isSaving) {
                        save()
                    }
                }
                .padding(20)
            }
            .navigationTitle("Daily Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
        .onAppear {
            enabled = manager.settings.dailyReminderEnabled
            var comps = DateComponents()
            comps.hour = manager.settings.reminderHour
            comps.minute = manager.settings.reminderMinute
            selectedTime = Calendar.current.date(from: comps) ?? Date()
            permissionDenied = manager.notificationManager.authorizationStatus == .denied
        }
        .preferredColorScheme(manager.preferredColorScheme)
    }

    private func save() {
        isSaving = true
        let comps = Calendar.current.dateComponents([.hour, .minute], from: selectedTime)
        let hour = comps.hour ?? 21
        let minute = comps.minute ?? 0
        Task {
            let ok = await manager.setDailyReminder(enabled: enabled, hour: hour, minute: minute)
            await MainActor.run {
                isSaving = false
                if enabled && !ok {
                    permissionDenied = true
                } else {
                    dismiss()
                }
            }
        }
    }
}

private struct AboutAppSheet: View {
    let version: String
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        NavigationStack {
            ZStack {
                JapTheme.screenBackgroundGradient(scheme).ignoresSafeArea()
                VStack(spacing: 18) {
                    LotusGlyph(size: 72, glowing: true)
                        .padding(.top, 28)

                    Text("Jap Counter")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(JapTheme.primaryText(scheme))

                    Text("Version \(version)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(JapTheme.lavender)

                    Text("Made by Harsh Bardhan Kumar (Krish Yogi)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(JapTheme.secondaryText(scheme))

                    Text("A quiet, native iOS mantra & meditation counter built for effortless daily chanting. No ads, no accounts, no tracking — all your progress stays privately on your iPhone.")
                        .font(.system(size: 14))
                        .foregroundStyle(JapTheme.secondaryText(scheme))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)

                    VStack(alignment: .leading, spacing: 8) {
                        Label("100% Offline & Private", systemImage: "lock.shield.fill")
                        Label("Native CoreHaptics & Audio", systemImage: "waveform")
                        Label("Atomic Local Data Safety", systemImage: "internaldrive.fill")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(JapTheme.primaryText(scheme))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .japGlassCard(cornerRadius: 18)
                    .padding(.top, 8)

                    Spacer()
                }
                .padding(24)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(JapTheme.lavender)
                }
            }
        }
    }
}

private struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
