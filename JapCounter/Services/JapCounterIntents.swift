import AppIntents
import Foundation

/// Siri & App Shortcut to jump straight into the Counter screen hands-free.
struct StartJapCounterIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Chanting"
    static let description = IntentDescription("Opens Jap Counter straight to your active mantra counter.")
    static let openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & ProvidesDialog {
        return .result(dialog: "Opening Jap Counter. Chant peacefully.")
    }
}

/// Siri intent to check today's chanting progress directly from persisted data.
struct CheckTodayChantsIntent: AppIntent {
    static let title: LocalizedStringResource = "Check Today's Chants"
    static let description = IntentDescription("Reads back your total repetitions and completed rounds today from Jap Counter.")
    static let openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let persistence = PersistenceManager()
        let snapshot = persistence.load()
        let engine = CounterEngine(snapshot: snapshot)
        let today = engine.totalRepetitions(on: Date())
        let rounds = engine.totalCompletedRounds(on: Date())
        let streak = engine.currentStreak(asOf: Date())

        let roundWord = rounds == 1 ? "round" : "rounds"
        let message: IntentDialog
        if today == 0 {
            message = "You haven't started chanting yet today. Say Start chanting in Jap Counter whenever you're ready."
        } else if streak > 0 {
            message = "Today you have chanted \(today) times across \(rounds) completed \(roundWord), with a \(streak)-day streak."
        } else {
            message = "Today you have chanted \(today) times across \(rounds) completed \(roundWord)."
        }
        return .result(dialog: message)
    }
}

/// Exposes clean native Siri phrases for Jap Counter without extra setup.
struct JapCounterShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartJapCounterIntent(),
            phrases: [
                "Open \(.applicationName)",
                "Start chanting in \(.applicationName)",
                "Start Jap in \(.applicationName)",
                "Continue my mantra in \(.applicationName)"
            ],
            shortTitle: "Start Chanting",
            systemImageName: "sparkles"
        )
        AppShortcut(
            intent: CheckTodayChantsIntent(),
            phrases: [
                "How many chants today in \(.applicationName)",
                "Check my progress in \(.applicationName)",
                "My Jap count in \(.applicationName)"
            ],
            shortTitle: "Today's Chants",
            systemImageName: "chart.bar.fill"
        )
    }
}
