import Foundation
import SwiftUI
import UIKit

public enum AppTab: Int, CaseIterable, Identifiable {
    case counter = 0
    case history = 1
    case settings = 2

    public var id: Int { rawValue }

    public var title: String {
        switch self {
        case .counter: return "Counter"
        case .history: return "History"
        case .settings: return "Settings"
        }
    }
}

@MainActor
public final class CounterManager: ObservableObject {
    @Published public private(set) var engine: CounterEngine
    @Published public var activeTab: AppTab = .counter {
        didSet { updateIdleTimer() }
    }
    @Published public var completionToPresent: CompletionSummary? = nil
    @Published public var isAppActive: Bool = true {
        didSet {
            updateIdleTimer()
            soundManager.updateAmbience(
                enabled: settings.backgroundAmbienceEnabled,
                volume: settings.ambienceVolume,
                isAppActive: isAppActive
            )
            if !isAppActive {
                persistence.saveNow(engine.snapshot)
            }
        }
    }
    @Published public var statusToast: String? = nil
    @Published public var milestonePulseID: Int = 0
    @Published public var companionEnabled: Bool = false {
        didSet {
            if companionEnabled {
                companionServer.start()
            } else {
                companionServer.stop()
            }
        }
    }
    @Published public private(set) var companionURL: String? = nil

    public let persistence: PersistenceManager
    public let hapticManager: HapticManager
    public let soundManager: SoundManager
    public let notificationManager: NotificationManager
    public let liveActivityManager: LiveActivityManager
    public let companionServer: LocalCompanionServer

    private var toastTask: Task<Void, Never>?
    private var isPresentingCompletion = false

    public init(
        persistence: PersistenceManager = PersistenceManager(),
        hapticManager: HapticManager? = nil,
        soundManager: SoundManager? = nil,
        notificationManager: NotificationManager? = nil,
        liveActivityManager: LiveActivityManager? = nil,
        companionServer: LocalCompanionServer? = nil
    ) {
        self.persistence = persistence
        self.hapticManager = hapticManager ?? HapticManager()
        let resolvedSoundManager = soundManager ?? SoundManager()
        self.soundManager = resolvedSoundManager
        self.notificationManager = notificationManager ?? NotificationManager()
        self.liveActivityManager = liveActivityManager ?? LiveActivityManager()
        let resolvedCompanion = companionServer ?? LocalCompanionServer()
        self.companionServer = resolvedCompanion

        let loaded = persistence.load()
        self.engine = CounterEngine(snapshot: loaded)

        updateIdleTimer()
        resolvedSoundManager.updateAmbience(
            enabled: loaded.settings.backgroundAmbienceEnabled,
            volume: loaded.settings.ambienceVolume,
            isAppActive: true
        )

        resolvedCompanion.onIncrement = { [weak self] in self?.increment() }
        resolvedCompanion.onUndo = { [weak self] in self?.undo() }
        resolvedCompanion.onReset = { [weak self] in self?.resetCurrentCounter() }
        resolvedCompanion.onSelectTarget = { [weak self] t in self?.setTarget(t) }
        resolvedCompanion.onSelectMantra = { [weak self] id in
            guard let self, let m = self.mantras.first(where: { $0.id == id }) else { return }
            self.selectMantra(m)
        }
        resolvedCompanion.stateJSONProvider = { [weak self] in
            self?.companionStateJSON() ?? Data("{}".utf8)
        }
        Task { @MainActor [weak self] in
            guard let self else { return }
            for await url in resolvedCompanion.$serverURLString.values {
                self.companionURL = url
            }
        }
    }

    private func companionStateJSON() -> Data {
        struct MantraDTO: Encodable { let id: String; let name: String }
        struct StateDTO: Encodable {
            let currentCount: Int
            let targetCount: Int
            let roundsToday: Int
            let totalToday: Int
            let streak: Int
            let mantraName: String
            let scriptText: String?
            let selectedMantraID: String
            let mantras: [MantraDTO]
        }
        let dto = StateDTO(
            currentCount: currentCount,
            targetCount: currentTarget,
            roundsToday: todayRounds,
            totalToday: todayTotal,
            streak: currentStreak,
            mantraName: selectedMantra.name,
            scriptText: selectedMantra.displayScript,
            selectedMantraID: selectedMantra.id.uuidString,
            mantras: mantras.map { MantraDTO(id: $0.id.uuidString, name: $0.name) }
        )
        return (try? JSONEncoder().encode(dto)) ?? Data("{}".utf8)
    }

    // MARK: - Read-only Convenience Accessors

    public var settings: UserSettings {
        engine.snapshot.settings
    }

    public var mantras: [Mantra] {
        engine.snapshot.mantras
    }

    public var selectedMantra: Mantra {
        engine.selectedMantra
    }

    public var currentCount: Int {
        engine.currentCount
    }

    public var currentTarget: Int {
        engine.currentTarget
    }

    public var remainingCount: Int {
        engine.remainingCount
    }

    public var completionFraction: Double {
        engine.completionFraction
    }

    public var completionPercentage: Int {
        engine.completionPercentage
    }

    public var canUndo: Bool {
        engine.canUndo
    }

    public var todayTotal: Int {
        engine.totalRepetitions(on: Date())
    }

    public var todayRounds: Int {
        engine.totalCompletedRounds(on: Date())
    }

    public var currentStreak: Int {
        engine.currentStreak(asOf: Date())
    }

    public var longestStreak: Int {
        engine.longestStreak()
    }

    public var lifetimeRepetitions: Int {
        engine.totalLifetimeRepetitions()
    }

    public var lifetimeRounds: Int {
        engine.totalLifetimeCompletedRounds()
    }

    public var dailyAverage: Int {
        engine.dailyAverage(asOf: Date())
    }

    // MARK: - Color Scheme

    public var preferredColorScheme: ColorScheme? {
        switch settings.appearance {
        case .dark: return .dark
        case .light: return .light
        case .auto: return nil
        }
    }

    // MARK: - Counting Operations

    public func increment() {
        // Guard against accidental counting during or behind completion presentation
        guard completionToPresent == nil, !isPresentingCompletion else { return }

        let result = engine.increment(now: Date())
        objectWillChange.send()
        persistence.saveAsync(engine.snapshot)

        if let completed = result.completedRound {
            isPresentingCompletion = true
            // Completion feedback (haptic + singing bowl)
            hapticManager.triggerCompletion(settings: settings)
            soundManager.playCompletion(
                volume: settings.soundVolume,
                enabled: settings.completionSoundEnabled
            )
            liveActivityManager.endAfterCompletion(
                targetCount: completed.targetCount,
                roundsToday: completed.roundsToday,
                totalToday: completed.totalToday,
                mantraName: completed.mantraName
            )
            // Small delay so ring visually finishes sweeping to 100% smoothly
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(180))
                if self.isPresentingCompletion && self.completionToPresent == nil {
                    self.completionToPresent = completed
                }
            }
        } else {
            if result.isMilestone && settings.milestoneFeedbackEnabled {
                milestonePulseID += 1
                hapticManager.triggerMilestone(settings: settings)
            } else {
                hapticManager.triggerCount(
                    count: result.newCount,
                    target: result.target,
                    settings: settings
                )
            }
            soundManager.playCount(
                sound: settings.selectedCountSound,
                volume: settings.soundVolume,
                enabled: settings.soundEffectsEnabled
            )
            syncLiveActivity()
        }
    }

    public func undo() {
        guard engine.undo(now: Date()) else { return }
        hapticManager.triggerLightUI()
        persistence.saveAsync(engine.snapshot)
        syncLiveActivity()
        objectWillChange.send()
    }

    public func resetCurrentCounter() {
        engine.resetCurrentCounter(now: Date())
        hapticManager.triggerLightUI()
        persistence.saveNow(engine.snapshot)
        liveActivityManager.endAll()
        objectWillChange.send()
        showToast("Counter reset to 0")
    }

    public func continueNextRound() {
        isPresentingCompletion = false
        completionToPresent = nil
        engine.continueNextRound(now: Date())
        hapticManager.triggerLightUI()
        persistence.saveNow(engine.snapshot)
        objectWillChange.send()
    }

    public func setTarget(_ target: Int) {
        engine.setTarget(target, applyAsDefault: true, now: Date())
        persistence.saveNow(engine.snapshot)
        hapticManager.triggerLightUI()
        syncLiveActivity()
        objectWillChange.send()
        showToast("Target set to \(engine.currentTarget)")
    }

    // MARK: - Mantras

    public func selectMantra(_ mantra: Mantra) {
        engine.selectMantra(id: mantra.id, now: Date())
        persistence.saveNow(engine.snapshot)
        hapticManager.triggerLightUI()
        syncLiveActivity()
        objectWillChange.send()
    }

    public func addCustomMantra(name: String, subtitle: String, scriptText: String? = nil, selectImmediately: Bool = true) {
        guard engine.addCustomMantra(name: name, subtitle: subtitle, scriptText: scriptText, selectImmediately: selectImmediately) != nil else { return }
        persistence.saveNow(engine.snapshot)
        objectWillChange.send()
        showToast("Mantra added")
    }

    public func updateMantra(id: UUID, name: String, subtitle: String, scriptText: String? = nil) {
        engine.updateMantra(id: id, name: name, subtitle: subtitle, scriptText: scriptText)
        persistence.saveNow(engine.snapshot)
        objectWillChange.send()
        showToast("Mantra updated")
    }

    public func deleteCustomMantra(id: UUID) {
        engine.deleteCustomMantra(id: id)
        persistence.saveNow(engine.snapshot)
        objectWillChange.send()
        showToast("Mantra removed")
    }

    // MARK: - Settings Mutations

    public func updateSettings(_ transform: (inout UserSettings) -> Void) {
        var copy = engine.snapshot.settings
        let oldAmbience = copy.backgroundAmbienceEnabled
        let oldAmbVol = copy.ambienceVolume
        let oldAwake = copy.keepScreenAwake
        let oldLive = copy.liveActivityEnabled
        transform(&copy)
        engine.snapshot.settings = copy
        persistence.saveAsync(engine.snapshot)
        objectWillChange.send()

        if oldAwake != copy.keepScreenAwake {
            updateIdleTimer()
        }
        if oldLive != copy.liveActivityEnabled {
            if copy.liveActivityEnabled {
                syncLiveActivity()
            } else {
                liveActivityManager.endAll()
            }
        }
        if oldAmbience != copy.backgroundAmbienceEnabled || oldAmbVol != copy.ambienceVolume {
            soundManager.updateAmbience(
                enabled: copy.backgroundAmbienceEnabled,
                volume: copy.ambienceVolume,
                isAppActive: isAppActive
            )
        }
    }

    public func syncLiveActivity() {
        liveActivityManager.sync(
            enabled: settings.liveActivityEnabled,
            currentCount: currentCount,
            targetCount: currentTarget,
            roundsToday: todayRounds,
            totalToday: todayTotal,
            mantraName: selectedMantra.name
        )
    }

    public func testHaptic() {
        hapticManager.triggerCount(
            count: max(1, currentCount),
            target: currentTarget,
            settings: settings,
            ignoreFrequency: true
        )
    }

    public func testCompletionHaptic() {
        hapticManager.triggerCompletion(settings: settings)
    }

    public func previewSound(_ sound: CountSound) {
        soundManager.previewCount(sound: sound, volume: settings.soundVolume)
    }

    public func previewCompletionSound() {
        soundManager.previewCompletion(volume: settings.soundVolume)
    }

    public func setDailyReminder(enabled: Bool, hour: Int, minute: Int) async -> Bool {
        if enabled {
            let scheduled = await notificationManager.scheduleDailyReminder(
                hour: hour,
                minute: minute,
                mantraName: selectedMantra.name
            )
            updateSettings {
                $0.dailyReminderEnabled = scheduled
                $0.reminderHour = hour
                $0.reminderMinute = minute
            }
            if scheduled {
                showToast("Daily reminder set")
            }
            return scheduled
        } else {
            notificationManager.cancelDailyReminder()
            updateSettings {
                $0.dailyReminderEnabled = false
                $0.reminderHour = hour
                $0.reminderMinute = minute
            }
            showToast("Daily reminder turned off")
            return true
        }
    }

    public func resetAllStatistics() {
        engine.resetAllStatistics()
        persistence.saveNow(engine.snapshot)
        objectWillChange.send()
        showToast("All statistics reset")
    }

    public func flushPersistence() {
        persistence.saveNow(engine.snapshot)
    }

    public func exportDataJSON() -> Data? {
        persistence.exportJSON(engine.snapshot)
    }

    // MARK: - Idle Timer (ONLY on Counter screen when enabled & active)

    public func updateIdleTimer() {
        let shouldStayAwake = isAppActive && activeTab == .counter && settings.keepScreenAwake
        UIApplication.shared.isIdleTimerDisabled = shouldStayAwake
    }

    private func showToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            statusToast = message
        }
        toastTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.easeOut(duration: 0.25)) {
                self.statusToast = nil
            }
        }
    }
}
