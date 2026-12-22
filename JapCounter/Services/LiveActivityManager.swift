import Foundation
import ActivityKit
import UIKit

/// Manages the iPhone 16 Dynamic Island & Lock Screen Live Activity during active chanting.
@MainActor
public final class LiveActivityManager {
    private var currentActivity: Activity<JapCounterActivityAttributes>?

    public init() {
        // Clear any stale activity left behind if the app was previously force-quit while suspended
        self.currentActivity = nil
        Self.endAllActivitiesImmediately()
    }

    public var isSupported: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    public func sync(
        enabled: Bool,
        currentCount: Int,
        targetCount: Int,
        roundsToday: Int,
        totalToday: Int,
        mantraName: String
    ) {
        guard enabled && isSupported else {
            endAll()
            return
        }

        // Only show Live Activity once chanting has started (or keep updating active one)
        guard currentCount > 0 || currentActivity != nil else { return }

        let state = JapCounterActivityAttributes.ContentState(
            currentCount: currentCount,
            targetCount: targetCount,
            roundsToday: roundsToday,
            totalToday: totalToday,
            mantraName: mantraName
        )
        // Mark stale after 15 minutes of inactivity so it never lingers forever if iOS terminates while suspended
        let staleDate = Date().addingTimeInterval(15 * 60)
        let content = ActivityContent(state: state, staleDate: staleDate)

        if let existing = currentActivity ?? Activity<JapCounterActivityAttributes>.activities.first {
            currentActivity = existing
            Task {
                await existing.update(content)
            }
        } else {
            let attributes = JapCounterActivityAttributes(sessionStartedAt: Date())
            do {
                currentActivity = try Activity.request(
                    attributes: attributes,
                    content: content,
                    pushType: nil
                )
            } catch {
                currentActivity = nil
            }
        }
    }

    public func endAfterCompletion(
        targetCount: Int,
        roundsToday: Int,
        totalToday: Int,
        mantraName: String
    ) {
        guard let existing = currentActivity ?? Activity<JapCounterActivityAttributes>.activities.first else { return }
        let finalState = JapCounterActivityAttributes.ContentState(
            currentCount: targetCount,
            targetCount: targetCount,
            roundsToday: roundsToday,
            totalToday: totalToday,
            mantraName: mantraName
        )
        let content = ActivityContent(state: finalState, staleDate: nil)
        currentActivity = nil
        Task {
            await existing.end(content, dismissalPolicy: .after(Date().addingTimeInterval(15)))
        }
    }

    public func endAll() {
        currentActivity = nil
        Self.endAllActivitiesImmediately()
    }

    /// Immediately ends all Live Activities. Safe to call during app termination.
    public static func endAllActivitiesImmediately() {
        let activities = Activity<JapCounterActivityAttributes>.activities
        guard !activities.isEmpty else { return }
        Task {
            for activity in activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }

    /// Blocks briefly (≤ 1.2s) inside applicationWillTerminate so iOS removes the
    /// Dynamic Island pill before the app process exits.
    public static func endAllSynchronouslyForTermination() {
        let activities = Activity<JapCounterActivityAttributes>.activities
        guard !activities.isEmpty else { return }

        let semaphore = DispatchSemaphore(value: 0)
        Task.detached(priority: .userInitiated) {
            await withTaskGroup(of: Void.self) { group in
                for activity in activities {
                    group.addTask {
                        await activity.end(nil, dismissalPolicy: .immediate)
                    }
                }
            }
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 1.2)
    }
}
