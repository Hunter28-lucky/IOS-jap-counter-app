import Foundation
import ActivityKit

/// Shared ActivityKit attributes used by both JapCounter app and JapCounterWidget extension.
public struct JapCounterActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable, Sendable {
        public var currentCount: Int
        public var targetCount: Int
        public var roundsToday: Int
        public var totalToday: Int
        public var mantraName: String

        public init(
            currentCount: Int,
            targetCount: Int,
            roundsToday: Int,
            totalToday: Int,
            mantraName: String
        ) {
            self.currentCount = max(0, currentCount)
            self.targetCount = max(1, targetCount)
            self.roundsToday = max(0, roundsToday)
            self.totalToday = max(0, totalToday)
            self.mantraName = mantraName
        }

        public var remaining: Int {
            max(0, targetCount - currentCount)
        }

        public var progress: Double {
            min(1.0, max(0.0, Double(currentCount) / Double(targetCount)))
        }

        public var percentage: Int {
            Int((progress * 100.0).rounded())
        }
    }

    public var sessionStartedAt: Date

    public init(sessionStartedAt: Date = Date()) {
        self.sessionStartedAt = sessionStartedAt
    }
}
