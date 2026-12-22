import Foundation
import CoreHaptics
import QuartzCore
import UIKit

@MainActor
public final class HapticManager {
    private var engine: CHHapticEngine?
    private let supportsHaptics: Bool
    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let softImpact = UIImpactFeedbackGenerator(style: .soft)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGen = UINotificationFeedbackGenerator()
    private var lastTriggerTime: CFTimeInterval = 0

    public init() {
        self.supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
        prepareGenerators()
        setupEngine()
    }

    public var isHardwareSupported: Bool {
        supportsHaptics
    }

    public func prepare() {
        prepareGenerators()
        startEngineIfNeeded()
    }

    private func prepareGenerators() {
        lightImpact.prepare()
        softImpact.prepare()
        mediumImpact.prepare()
        rigidImpact.prepare()
        heavyImpact.prepare()
        notificationGen.prepare()
    }

    private func setupEngine() {
        guard supportsHaptics else { return }
        do {
            let newEngine = try CHHapticEngine()
            newEngine.isAutoShutdownEnabled = true
            newEngine.playsHapticsOnly = true
            newEngine.resetHandler = { [weak self] in
                Task { @MainActor in
                    self?.startEngineIfNeeded()
                }
            }
            newEngine.stoppedHandler = { _ in }
            engine = newEngine
            try newEngine.start()
        } catch {
            engine = nil
        }
    }

    private func startEngineIfNeeded() {
        guard supportsHaptics else { return }
        if engine == nil {
            setupEngine()
            return
        }
        try? engine?.start()
    }

    /// Triggers count haptic honoring master toggle, frequency, intensity, pattern, and anti-duplicate guard.
    public func triggerCount(
        count: Int,
        target: Int,
        settings: UserSettings,
        ignoreFrequency: Bool = false
    ) {
        guard settings.hapticEnabled else { return }
        if !ignoreFrequency && !settings.hapticFrequency.shouldTrigger(for: count, target: target) {
            return
        }

        // Prevent accidental duplicate haptic spikes within 18ms
        let now = CACurrentMediaTime()
        if !ignoreFrequency && (now - lastTriggerTime) < 0.018 {
            return
        }
        lastTriggerTime = now

        playPattern(
            settings.hapticPattern,
            intensity: settings.hapticIntensity,
            customPulseCount: settings.customPulseCount,
            customSharpness: Float(settings.customSharpness),
            customGapSeconds: settings.customPulseGapMs / 1000.0
        )
    }

    /// Plays a chosen count pattern directly (also used by Test Haptic button).
    public func playPattern(
        _ pattern: HapticPattern,
        intensity: HapticIntensity,
        customPulseCount: Int = 2,
        customSharpness: Float = 0.55,
        customGapSeconds: TimeInterval = 0.09
    ) {
        let strength = intensity.normalizedValue

        if supportsHaptics, playCoreHapticsPattern(
            pattern,
            strength: strength,
            customPulseCount: customPulseCount,
            customSharpness: customSharpness,
            customGapSeconds: customGapSeconds
        ) {
            return
        }

        // Reliable UIKit fallback if CoreHaptics engine is unavailable
        let cgStrength = CGFloat(strength)
        switch pattern {
        case .lightTap:
            lightImpact.impactOccurred(intensity: cgStrength)
            lightImpact.prepare()
        case .softTap:
            softImpact.impactOccurred(intensity: cgStrength)
            softImpact.prepare()
        case .firmTap:
            rigidImpact.impactOccurred(intensity: cgStrength)
            rigidImpact.prepare()
        case .doubleTap:
            mediumImpact.impactOccurred(intensity: cgStrength)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(85))
                self.lightImpact.impactOccurred(intensity: max(0.3, cgStrength * 0.85))
            }
        case .custom:
            let pulses = min(4, max(1, customPulseCount))
            let gapMs = Int(min(260, max(45, customGapSeconds * 1000)))
            let gen = customSharpness > 0.65 ? rigidImpact : (customSharpness > 0.35 ? mediumImpact : softImpact)
            gen.impactOccurred(intensity: cgStrength)
            if pulses > 1 {
                Task { @MainActor in
                    for _ in 1..<pulses {
                        try? await Task.sleep(for: .milliseconds(gapMs))
                        gen.impactOccurred(intensity: cgStrength)
                    }
                }
            }
        }
    }

    public func triggerCompletion(settings: UserSettings) {
        guard settings.hapticEnabled else { return }
        let pattern = settings.completionHapticPattern
        guard pattern != .off else { return }

        if supportsHaptics, playCoreHapticsCompletion(pattern, strength: settings.hapticIntensity.normalizedValue) {
            return
        }

        switch pattern {
        case .joyfulTriple, .sereneWave, .simpleSuccess:
            notificationGen.notificationOccurred(.success)
            notificationGen.prepare()
        case .templePulse:
            heavyImpact.impactOccurred(intensity: 0.95)
            Task { @MainActor in
                try? await Task.sleep(for: .milliseconds(160))
                self.mediumImpact.impactOccurred(intensity: 0.8)
            }
        case .off:
            break
        }
    }

    public func triggerLightUI() {
        lightImpact.impactOccurred(intensity: 0.5)
        lightImpact.prepare()
    }

    /// Subtle breathing double-tap pulse felt at 25%, 50%, and 75% milestones (e.g., 27, 54, 81).
    public func triggerMilestone(settings: UserSettings) {
        guard settings.hapticEnabled, settings.milestoneFeedbackEnabled else { return }
        let strength = min(1.0, max(0.35, settings.hapticIntensity.normalizedValue))
        if supportsHaptics {
            startEngineIfNeeded()
            if let engine {
                let events = [
                    makeTransient(at: 0.0, intensity: strength * 0.72, sharpness: 0.35),
                    makeTransient(at: 0.11, intensity: min(1.0, strength * 0.96), sharpness: 0.58)
                ]
                if dispatch(events: events, on: engine) { return }
            }
        }
        mediumImpact.impactOccurred(intensity: CGFloat(strength))
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(110))
            self.softImpact.impactOccurred(intensity: CGFloat(max(0.35, strength * 0.85)))
        }
    }

    // MARK: - CoreHaptics Synthesis

    private func playCoreHapticsPattern(
        _ pattern: HapticPattern,
        strength: Float,
        customPulseCount: Int,
        customSharpness: Float,
        customGapSeconds: TimeInterval
    ) -> Bool {
        startEngineIfNeeded()
        guard let engine else { return false }

        var events: [CHHapticEvent] = []
        switch pattern {
        case .lightTap:
            events = [makeTransient(at: 0, intensity: strength * 0.68, sharpness: 0.42)]
        case .softTap:
            events = [makeTransient(at: 0, intensity: strength * 0.82, sharpness: 0.22)]
        case .firmTap:
            events = [makeTransient(at: 0, intensity: min(1.0, strength * 1.0), sharpness: 0.78)]
        case .doubleTap:
            events = [
                makeTransient(at: 0, intensity: strength * 0.88, sharpness: 0.55),
                makeTransient(at: 0.085, intensity: strength * 0.62, sharpness: 0.40)
            ]
        case .custom:
            let count = min(4, max(1, customPulseCount))
            let gap = min(0.26, max(0.045, customGapSeconds))
            let sharp = min(1.0, max(0.05, customSharpness))
            for i in 0..<count {
                events.append(makeTransient(at: Double(i) * gap, intensity: strength, sharpness: sharp))
            }
        }

        return dispatch(events: events, on: engine)
    }

    private func playCoreHapticsCompletion(_ pattern: CompletionHapticPattern, strength: Float) -> Bool {
        startEngineIfNeeded()
        guard let engine else { return false }

        var events: [CHHapticEvent] = []
        switch pattern {
        case .joyfulTriple:
            events = [
                makeTransient(at: 0.0, intensity: min(1.0, strength * 0.65), sharpness: 0.35),
                makeTransient(at: 0.12, intensity: min(1.0, strength * 0.85), sharpness: 0.55),
                makeTransient(at: 0.26, intensity: min(1.0, strength * 1.0), sharpness: 0.75)
            ]
        case .sereneWave:
            events = [
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: min(1.0, strength * 0.8)),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.18)
                    ],
                    relativeTime: 0.0,
                    duration: 0.55
                )
            ]
        case .templePulse:
            events = [
                makeTransient(at: 0.0, intensity: min(1.0, strength * 0.95), sharpness: 0.80),
                makeTransient(at: 0.18, intensity: min(1.0, strength * 0.72), sharpness: 0.45)
            ]
        case .simpleSuccess:
            events = [
                makeTransient(at: 0.0, intensity: min(1.0, strength * 0.75), sharpness: 0.50),
                makeTransient(at: 0.09, intensity: min(1.0, strength * 0.95), sharpness: 0.70)
            ]
        case .off:
            return true
        }

        return dispatch(events: events, on: engine)
    }

    private func makeTransient(at time: TimeInterval, intensity: Float, sharpness: Float) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: min(1.0, max(0.05, intensity))),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: min(1.0, max(0.05, sharpness)))
            ],
            relativeTime: time
        )
    }

    private func dispatch(events: [CHHapticEvent], on engine: CHHapticEngine) -> Bool {
        do {
            let hapticPattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: hapticPattern)
            try player.start(atTime: 0)
            return true
        } catch {
            return false
        }
    }
}
