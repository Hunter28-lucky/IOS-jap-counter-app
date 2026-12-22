import Foundation

public struct PrayerSession: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public var date: Date
    public var dayKey: String
    public var mantraID: UUID
    public var mantraName: String
    public var repetitions: Int
    public var completedRounds: Int
    public var targetCount: Int
    public var lastUpdated: Date

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        dayKey: String,
        mantraID: UUID,
        mantraName: String,
        repetitions: Int = 0,
        completedRounds: Int = 0,
        targetCount: Int = 108,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.dayKey = dayKey
        self.mantraID = mantraID
        self.mantraName = mantraName
        self.repetitions = repetitions
        self.completedRounds = completedRounds
        self.targetCount = targetCount
        self.lastUpdated = lastUpdated
    }
}

public struct MantraProgress: Codable, Equatable, Sendable {
    public var currentCount: Int
    public var targetCount: Int
    public var undoHistory: [Int]
    public var lastUpdated: Date

    public init(
        currentCount: Int = 0,
        targetCount: Int = 108,
        undoHistory: [Int] = [],
        lastUpdated: Date = Date()
    ) {
        self.currentCount = max(0, currentCount)
        self.targetCount = max(1, targetCount)
        self.undoHistory = undoHistory
        self.lastUpdated = lastUpdated
    }
}

public struct DailyStatPoint: Identifiable, Equatable, Sendable {
    public let id: String
    public let date: Date
    public let shortLabel: String
    public let dayNumberLabel: String
    public let repetitions: Int
    public let completedRounds: Int
    public let isCompletedDay: Bool

    public init(
        id: String,
        date: Date,
        shortLabel: String,
        dayNumberLabel: String,
        repetitions: Int,
        completedRounds: Int,
        isCompletedDay: Bool
    ) {
        self.id = id
        self.date = date
        self.shortLabel = shortLabel
        self.dayNumberLabel = dayNumberLabel
        self.repetitions = repetitions
        self.completedRounds = completedRounds
        self.isCompletedDay = isCompletedDay
    }
}

public enum HistoryTimeRange: String, CaseIterable, Identifiable, Sendable {
    case sevenDays = "7 Days"
    case thirtyDays = "30 Days"
    case threeMonths = "3 Months"

    public var id: String { rawValue }

    public var dayCount: Int {
        switch self {
        case .sevenDays: return 7
        case .thirtyDays: return 30
        case .threeMonths: return 90
        }
    }
}

public enum StatsPeriod: String, CaseIterable, Identifiable, Sendable {
    case overview = "Overview"
    case weekly = "Weekly"
    case monthly = "Monthly"

    public var id: String { rawValue }
}

public struct CompletionSummary: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let targetCount: Int
    public let mantraName: String
    public let roundsToday: Int
    public let totalToday: Int
    public let completedAt: Date

    public init(
        id: UUID = UUID(),
        targetCount: Int,
        mantraName: String,
        roundsToday: Int,
        totalToday: Int,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.targetCount = targetCount
        self.mantraName = mantraName
        self.roundsToday = roundsToday
        self.totalToday = totalToday
        self.completedAt = completedAt
    }
}

public struct AppSnapshot: Codable, Equatable, Sendable {
    public var schemaVersion: Int
    public var settings: UserSettings
    public var mantras: [Mantra]
    public var selectedMantraID: UUID
    public var progressByMantra: [UUID: MantraProgress]
    public var sessions: [PrayerSession]

    public init(
        schemaVersion: Int = 1,
        settings: UserSettings = UserSettings(),
        mantras: [Mantra] = Mantra.builtInMantras,
        selectedMantraID: UUID = Mantra.defaultOmNamahShivayaID,
        progressByMantra: [UUID: MantraProgress] = [:],
        sessions: [PrayerSession] = []
    ) {
        self.schemaVersion = schemaVersion
        self.settings = settings
        self.mantras = mantras
        self.selectedMantraID = selectedMantraID
        self.progressByMantra = progressByMantra
        self.sessions = sessions
    }
}
