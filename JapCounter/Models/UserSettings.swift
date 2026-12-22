import Foundation

public enum AppAppearance: String, CaseIterable, Identifiable, Codable, Sendable {
    case auto = "Auto"
    case light = "Light"
    case dark = "Dark"

    public var id: String { rawValue }
}

public enum HapticIntensity: String, CaseIterable, Identifiable, Codable, Sendable {
    case light = "Light"
    case medium = "Medium"
    case strong = "Strong"

    public var id: String { rawValue }

    public var normalizedValue: Float {
        switch self {
        case .light: return 0.42
        case .medium: return 0.72
        case .strong: return 1.0
        }
    }

    public var subtitle: String {
        switch self {
        case .light: return "Gentle and whisper-quiet feedback"
        case .medium: return "Balanced tactile mala bead click"
        case .strong: return "Crisp, unmistakable pulse on each tap"
        }
    }
}

public enum HapticPattern: String, CaseIterable, Identifiable, Codable, Sendable {
    case lightTap = "Light Tap"
    case softTap = "Soft Tap"
    case firmTap = "Firm Tap"
    case doubleTap = "Double Tap"
    case custom = "Custom"

    public var id: String { rawValue }

    public var descriptionText: String {
        switch self {
        case .lightTap: return "A subtle single tap on each count"
        case .softTap: return "Rounded, gentle tactile feedback"
        case .firmTap: return "Defined, crisp feedback pulse"
        case .doubleTap: return "Two quick pulses for bead rhythm"
        case .custom: return "Tune pulse count, sharpness & gap"
        }
    }
}

public enum CompletionHapticPattern: String, CaseIterable, Identifiable, Codable, Sendable {
    case joyfulTriple = "Triple Rise"
    case sereneWave = "Serene Wave"
    case templePulse = "Temple Pulse"
    case simpleSuccess = "Classic Success"
    case off = "Disabled"

    public var id: String { rawValue }

    public var descriptionText: String {
        switch self {
        case .joyfulTriple: return "Three ascending celebratory pulses"
        case .sereneWave: return "Slow, gentle resonant swell"
        case .templePulse: return "Firm double bell-like vibration"
        case .simpleSuccess: return "Standard iOS success notification"
        case .off: return "No vibration on round completion"
        }
    }
}

public enum HapticFrequency: String, CaseIterable, Identifiable, Codable, Sendable {
    case everyCount = "Every count"
    case every5 = "Every 5 counts"
    case every10 = "Every 10 counts"
    case every108Completion = "Every 108 completion"
    case disabled = "Disabled"

    public var id: String { rawValue }

    public func shouldTrigger(for count: Int, target: Int) -> Bool {
        guard count > 0 else { return false }
        switch self {
        case .everyCount: return true
        case .every5: return count % 5 == 0
        case .every10: return count % 10 == 0
        case .every108Completion: return count % max(1, target) == 0 || count % 108 == 0
        case .disabled: return false
        }
    }
}

public enum CountSound: String, CaseIterable, Identifiable, Codable, Sendable {
    case softBead = "Soft Bead"
    case crystalChime = "Crystal Chime"
    case templePing = "Temple Ping"
    case waterDrop = "Water Drop"
    case silent = "None"

    public var id: String { rawValue }

    public var resourceName: String? {
        switch self {
        case .softBead: return "count_soft_bead"
        case .crystalChime: return "count_crystal_chime"
        case .templePing: return "count_temple_ping"
        case .waterDrop: return "count_water_drop"
        case .silent: return nil
        }
    }

    public var subtitle: String {
        switch self {
        case .softBead: return "Warm wooden mala bead tap"
        case .crystalChime: return "Delicate high crystal pluck"
        case .templePing: return "Gentle bronze bell harmonic"
        case .waterDrop: return "Soft calm water droplet"
        case .silent: return "Keep count sound silent"
        }
    }
}

public struct UserSettings: Codable, Equatable, Sendable {
    // Prayer
    public var defaultTargetCount: Int = 108
    public var keepScreenAwake: Bool = true

    // Appearance
    public var appearance: AppAppearance = .dark

    // Haptics
    public var hapticEnabled: Bool = true
    public var hapticIntensity: HapticIntensity = .medium
    public var hapticPattern: HapticPattern = .softTap
    public var completionHapticPattern: CompletionHapticPattern = .joyfulTriple
    public var hapticFrequency: HapticFrequency = .everyCount
    public var customPulseCount: Int = 2
    public var customSharpness: Double = 0.55
    public var customPulseGapMs: Double = 90

    // Sound
    public var soundEffectsEnabled: Bool = true
    public var completionSoundEnabled: Bool = true
    public var selectedCountSound: CountSound = .softBead
    public var soundVolume: Double = 0.55
    public var backgroundAmbienceEnabled: Bool = false
    public var ambienceVolume: Double = 0.25

    // Daily reminder
    public var dailyReminderEnabled: Bool = false
    public var reminderHour: Int = 21
    public var reminderMinute: Int = 0

    // Accessibility / visual polish
    public var showSecondaryPlusButton: Bool = false
    public var milestoneFeedbackEnabled: Bool = true
    public var showMantraScript: Bool = true
    public var liveActivityEnabled: Bool = true
    public var ambientBreathingEnabled: Bool = true

    public init() {}

    /// Backwards-compatible decoding so previously saved user settings migrate smoothly without data loss.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        defaultTargetCount = try c.decodeIfPresent(Int.self, forKey: .defaultTargetCount) ?? 108
        keepScreenAwake = try c.decodeIfPresent(Bool.self, forKey: .keepScreenAwake) ?? true
        appearance = try c.decodeIfPresent(AppAppearance.self, forKey: .appearance) ?? .dark
        hapticEnabled = try c.decodeIfPresent(Bool.self, forKey: .hapticEnabled) ?? true
        hapticIntensity = try c.decodeIfPresent(HapticIntensity.self, forKey: .hapticIntensity) ?? .medium
        hapticPattern = try c.decodeIfPresent(HapticPattern.self, forKey: .hapticPattern) ?? .softTap
        completionHapticPattern = try c.decodeIfPresent(CompletionHapticPattern.self, forKey: .completionHapticPattern) ?? .joyfulTriple
        hapticFrequency = try c.decodeIfPresent(HapticFrequency.self, forKey: .hapticFrequency) ?? .everyCount
        customPulseCount = try c.decodeIfPresent(Int.self, forKey: .customPulseCount) ?? 2
        customSharpness = try c.decodeIfPresent(Double.self, forKey: .customSharpness) ?? 0.55
        customPulseGapMs = try c.decodeIfPresent(Double.self, forKey: .customPulseGapMs) ?? 90
        soundEffectsEnabled = try c.decodeIfPresent(Bool.self, forKey: .soundEffectsEnabled) ?? true
        completionSoundEnabled = try c.decodeIfPresent(Bool.self, forKey: .completionSoundEnabled) ?? true
        selectedCountSound = try c.decodeIfPresent(CountSound.self, forKey: .selectedCountSound) ?? .softBead
        soundVolume = try c.decodeIfPresent(Double.self, forKey: .soundVolume) ?? 0.55
        backgroundAmbienceEnabled = try c.decodeIfPresent(Bool.self, forKey: .backgroundAmbienceEnabled) ?? false
        ambienceVolume = try c.decodeIfPresent(Double.self, forKey: .ambienceVolume) ?? 0.25
        dailyReminderEnabled = try c.decodeIfPresent(Bool.self, forKey: .dailyReminderEnabled) ?? false
        reminderHour = try c.decodeIfPresent(Int.self, forKey: .reminderHour) ?? 21
        reminderMinute = try c.decodeIfPresent(Int.self, forKey: .reminderMinute) ?? 0
        showSecondaryPlusButton = try c.decodeIfPresent(Bool.self, forKey: .showSecondaryPlusButton) ?? false
        milestoneFeedbackEnabled = try c.decodeIfPresent(Bool.self, forKey: .milestoneFeedbackEnabled) ?? true
        showMantraScript = try c.decodeIfPresent(Bool.self, forKey: .showMantraScript) ?? true
        liveActivityEnabled = try c.decodeIfPresent(Bool.self, forKey: .liveActivityEnabled) ?? true
        ambientBreathingEnabled = try c.decodeIfPresent(Bool.self, forKey: .ambientBreathingEnabled) ?? true
    }

    public static let presetTargets: [Int] = [11, 21, 51, 108, 216, 1008]

    public var formattedReminderTime: String {
        var comps = DateComponents()
        comps.hour = reminderHour
        comps.minute = reminderMinute
        let date = Calendar.current.date(from: comps) ?? Date()
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
