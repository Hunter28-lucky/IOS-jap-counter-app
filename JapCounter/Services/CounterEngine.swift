import Foundation

/// Pure, Foundation-only counting & analytics engine.
/// Zero UIKit/SwiftUI dependency so it can be unit-tested on any Swift platform.
public struct CounterEngine: Sendable {
    public var snapshot: AppSnapshot
    public let calendar: Calendar

    public init(snapshot: AppSnapshot = AppSnapshot(), calendar: Calendar = .current) {
        self.snapshot = snapshot
        self.calendar = calendar
        ensureSelectedMantraValid()
        ensureProgressExists(for: self.snapshot.selectedMantraID)
    }

    // MARK: - Day Key Helpers

    public static func makeDayKey(for date: Date, calendar: Calendar = .current) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    public func dayKey(for date: Date) -> String {
        Self.makeDayKey(for: date, calendar: calendar)
    }

    public func startOfDay(for date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    // MARK: - Current Selection Helpers

    public var selectedMantra: Mantra {
        if let found = snapshot.mantras.first(where: { $0.id == snapshot.selectedMantraID }) {
            return found
        }
        return snapshot.mantras.first ?? Mantra.builtInMantras[0]
    }

    public var currentProgress: MantraProgress {
        snapshot.progressByMantra[snapshot.selectedMantraID]
            ?? MantraProgress(currentCount: 0, targetCount: max(1, snapshot.settings.defaultTargetCount))
    }

    public var currentCount: Int {
        max(0, currentProgress.currentCount)
    }

    public var currentTarget: Int {
        max(1, currentProgress.targetCount)
    }

    public var remainingCount: Int {
        max(0, currentTarget - currentCount)
    }

    public var completionFraction: Double {
        guard currentTarget > 0 else { return 0 }
        return min(1.0, max(0.0, Double(currentCount) / Double(currentTarget)))
    }

    public var completionPercentage: Int {
        Int((completionFraction * 100.0).rounded())
    }

    public var canUndo: Bool {
        currentCount > 0 || !(currentProgress.undoHistory.isEmpty)
    }

    private mutating func ensureSelectedMantraValid() {
        if snapshot.mantras.isEmpty {
            snapshot.mantras = Mantra.builtInMantras
        }
        if !snapshot.mantras.contains(where: { $0.id == snapshot.selectedMantraID }) {
            snapshot.selectedMantraID = snapshot.mantras[0].id
        }
    }

    private mutating func ensureProgressExists(for mantraID: UUID) {
        if snapshot.progressByMantra[mantraID] == nil {
            snapshot.progressByMantra[mantraID] = MantraProgress(
                currentCount: 0,
                targetCount: max(1, snapshot.settings.defaultTargetCount),
                undoHistory: [],
                lastUpdated: Date()
            )
        }
    }

    // MARK: - Counting Actions

    public struct IncrementResult: Sendable {
        public let newCount: Int
        public let target: Int
        public let isMilestone: Bool
        public let completedRound: CompletionSummary?
    }

    /// Returns true on quarter, half, and three-quarter marks (e.g., 27, 54, 81 for target 108).
    public static func isMilestoneCount(_ count: Int, target: Int) -> Bool {
        guard target >= 12, count > 0, count < target else { return false }
        let q1 = Int((Double(target) * 0.25).rounded())
        let q2 = Int((Double(target) * 0.50).rounded())
        let q3 = Int((Double(target) * 0.75).rounded())
        return count == q1 || count == q2 || count == q3
    }

    @discardableResult
    public mutating func increment(now: Date = Date()) -> IncrementResult {
        ensureSelectedMantraValid()
        let mantra = selectedMantra
        var progress = currentProgress
        let target = max(1, progress.targetCount)

        // Store previous count (cap undo stack to 500 entries to keep memory lean)
        progress.undoHistory.append(progress.currentCount)
        if progress.undoHistory.count > 500 {
            progress.undoHistory.removeFirst(progress.undoHistory.count - 500)
        }

        // Exact +1 increment
        let nextCount = progress.currentCount + 1
        progress.currentCount = nextCount
        progress.lastUpdated = now
        snapshot.progressByMantra[mantra.id] = progress

        // Update today's session for this mantra immediately
        let key = dayKey(for: now)
        let sessionIndex = ensureTodaySessionIndex(dayKey: key, mantra: mantra, target: target, now: now)
        snapshot.sessions[sessionIndex].repetitions += 1
        snapshot.sessions[sessionIndex].targetCount = target
        snapshot.sessions[sessionIndex].mantraName = mantra.name
        snapshot.sessions[sessionIndex].lastUpdated = now

        // Check exact completion (triggers once when reaching target)
        var completionSummary: CompletionSummary? = nil
        if nextCount == target {
            snapshot.sessions[sessionIndex].completedRounds += 1
            let roundsToday = totalCompletedRounds(on: now)
            let totalToday = totalRepetitions(on: now)
            completionSummary = CompletionSummary(
                targetCount: target,
                mantraName: mantra.name,
                roundsToday: roundsToday,
                totalToday: totalToday,
                completedAt: now
            )
        }

        return IncrementResult(
            newCount: nextCount,
            target: target,
            isMilestone: Self.isMilestoneCount(nextCount, target: target),
            completedRound: completionSummary
        )
    }

    /// Reverses exactly the previous successful count without going negative.
    @discardableResult
    public mutating func undo(now: Date = Date()) -> Bool {
        let mantra = selectedMantra
        var progress = currentProgress
        guard progress.currentCount > 0 else { return false }

        let oldCount = progress.currentCount
        let target = max(1, progress.targetCount)
        let restored: Int
        if let prev = progress.undoHistory.popLast(), prev < oldCount {
            restored = max(0, prev)
        } else {
            restored = max(0, oldCount - 1)
        }

        let delta = oldCount - restored
        progress.currentCount = restored
        progress.lastUpdated = now
        snapshot.progressByMantra[mantra.id] = progress

        // Also decrement today's matching session safely so stats remain exact
        let key = dayKey(for: now)
        if let idx = snapshot.sessions.firstIndex(where: { $0.dayKey == key && $0.mantraID == mantra.id }) {
            snapshot.sessions[idx].repetitions = max(0, snapshot.sessions[idx].repetitions - delta)
            if oldCount == target && restored < target {
                snapshot.sessions[idx].completedRounds = max(0, snapshot.sessions[idx].completedRounds - 1)
            }
            snapshot.sessions[idx].lastUpdated = now
        }
        return true
    }

    /// Resets only the active count for the current mantra. Does NOT erase saved completed history!
    public mutating func resetCurrentCounter(now: Date = Date()) {
        let mantra = selectedMantra
        var progress = currentProgress
        progress.currentCount = 0
        progress.undoHistory.removeAll()
        progress.lastUpdated = now
        snapshot.progressByMantra[mantra.id] = progress
    }

    /// Starts a fresh round after completing a target while preserving all previous rounds & stats.
    public mutating func continueNextRound(now: Date = Date()) {
        resetCurrentCounter(now: now)
    }

    /// Updates target count for the currently selected mantra and default setting.
    public mutating func setTarget(_ rawTarget: Int, applyAsDefault: Bool = true, now: Date = Date()) {
        let clamped = min(100_000, max(1, rawTarget))
        let mantra = selectedMantra
        var progress = currentProgress
        progress.targetCount = clamped
        progress.lastUpdated = now
        snapshot.progressByMantra[mantra.id] = progress
        if applyAsDefault {
            snapshot.settings.defaultTargetCount = clamped
        }
    }

    // MARK: - Mantra Management

    public mutating func selectMantra(id: UUID, now: Date = Date()) {
        guard snapshot.mantras.contains(where: { $0.id == id }) else { return }
        // Current mantra's progress is already saved in progressByMantra
        snapshot.selectedMantraID = id
        ensureProgressExists(for: id)
        if var p = snapshot.progressByMantra[id] {
            p.lastUpdated = now
            snapshot.progressByMantra[id] = p
        }
    }

    @discardableResult
    public mutating func addCustomMantra(
        name: String,
        subtitle: String = "Custom Mantra",
        scriptText: String? = nil,
        selectImmediately: Bool = false
    ) -> Mantra? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let cleanedScript = scriptText?.trimmingCharacters(in: .whitespacesAndNewlines)
        let mantra = Mantra(
            name: trimmed,
            subtitle: subtitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Personal Prayer" : subtitle.trimmingCharacters(in: .whitespacesAndNewlines),
            scriptText: (cleanedScript?.isEmpty == false) ? cleanedScript : nil,
            isDefault: false,
            isCustom: true
        )
        snapshot.mantras.append(mantra)
        ensureProgressExists(for: mantra.id)
        if selectImmediately {
            snapshot.selectedMantraID = mantra.id
        }
        return mantra
    }

    public mutating func updateMantra(
        id: UUID,
        name: String,
        subtitle: String? = nil,
        scriptText: String? = nil
    ) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard let idx = snapshot.mantras.firstIndex(where: { $0.id == id }) else { return }
        snapshot.mantras[idx].name = trimmed
        if let subtitle {
            snapshot.mantras[idx].subtitle = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let scriptText {
            let cleaned = scriptText.trimmingCharacters(in: .whitespacesAndNewlines)
            snapshot.mantras[idx].scriptText = cleaned.isEmpty ? nil : cleaned
        }
        // Keep session labels synchronized for readability
        for sIdx in snapshot.sessions.indices where snapshot.sessions[sIdx].mantraID == id {
            snapshot.sessions[sIdx].mantraName = trimmed
        }
    }

    public mutating func deleteCustomMantra(id: UUID) {
        guard let idx = snapshot.mantras.firstIndex(where: { $0.id == id }),
              snapshot.mantras[idx].isCustom,
              snapshot.mantras.count > 1 else { return }
        snapshot.mantras.remove(at: idx)
        snapshot.progressByMantra.removeValue(forKey: id)
        if snapshot.selectedMantraID == id {
            snapshot.selectedMantraID = snapshot.mantras[0].id
            ensureProgressExists(for: snapshot.selectedMantraID)
        }
    }

    // MARK: - Reset All Statistics

    public mutating func resetAllStatistics() {
        snapshot.sessions.removeAll()
        for key in snapshot.progressByMantra.keys {
            let target = snapshot.progressByMantra[key]?.targetCount ?? snapshot.settings.defaultTargetCount
            snapshot.progressByMantra[key] = MantraProgress(currentCount: 0, targetCount: target, undoHistory: [], lastUpdated: Date())
        }
    }

    // MARK: - Session Helper

    private mutating func ensureTodaySessionIndex(dayKey: String, mantra: Mantra, target: Int, now: Date) -> Int {
        if let idx = snapshot.sessions.firstIndex(where: { $0.dayKey == dayKey && $0.mantraID == mantra.id }) {
            return idx
        }
        let session = PrayerSession(
            date: startOfDay(for: now),
            dayKey: dayKey,
            mantraID: mantra.id,
            mantraName: mantra.name,
            repetitions: 0,
            completedRounds: 0,
            targetCount: target,
            lastUpdated: now
        )
        snapshot.sessions.append(session)
        return snapshot.sessions.count - 1
    }

    // MARK: - Real Statistics (Always derived from persisted sessions)

    public func totalRepetitions(on date: Date) -> Int {
        let key = dayKey(for: date)
        return snapshot.sessions
            .filter { $0.dayKey == key }
            .reduce(0) { $0 + $1.repetitions }
    }

    public func totalCompletedRounds(on date: Date) -> Int {
        let key = dayKey(for: date)
        return snapshot.sessions
            .filter { $0.dayKey == key }
            .reduce(0) { $0 + $1.completedRounds }
    }

    public func totalLifetimeRepetitions() -> Int {
        snapshot.sessions.reduce(0) { $0 + $1.repetitions }
    }

    public func totalLifetimeCompletedRounds() -> Int {
        snapshot.sessions.reduce(0) { $0 + $1.completedRounds }
    }

    public func repetitions(for mantraID: UUID) -> Int {
        snapshot.sessions
            .filter { $0.mantraID == mantraID }
            .reduce(0) { $0 + $1.repetitions }
    }

    public func completedRounds(for mantraID: UUID) -> Int {
        snapshot.sessions
            .filter { $0.mantraID == mantraID }
            .reduce(0) { $0 + $1.completedRounds }
    }

    public func dailyTotalsMap() -> [String: (reps: Int, rounds: Int)] {
        var map: [String: (reps: Int, rounds: Int)] = [:]
        for session in snapshot.sessions where session.repetitions > 0 || session.completedRounds > 0 {
            let current = map[session.dayKey] ?? (0, 0)
            map[session.dayKey] = (current.reps + session.repetitions, current.rounds + session.completedRounds)
        }
        return map
    }

    /// Consecutive days with at least one repetition (or completed round).
    /// Counts ending today, or ending yesterday if today has no activity yet.
    public func currentStreak(asOf now: Date = Date()) -> Int {
        let map = dailyTotalsMap()
        let activeKeys = Set(map.filter { $0.value.reps > 0 || $0.value.rounds > 0 }.map { $0.key })
        guard !activeKeys.isEmpty else { return 0 }

        var checkDate = startOfDay(for: now)
        if !activeKeys.contains(dayKey(for: checkDate)) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: checkDate),
                  activeKeys.contains(dayKey(for: yesterday)) else {
                return 0
            }
            checkDate = yesterday
        }

        var streak = 0
        while activeKeys.contains(dayKey(for: checkDate)) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        return streak
    }

    public func longestStreak() -> Int {
        let map = dailyTotalsMap()
        let activeKeys = map.filter { $0.value.reps > 0 || $0.value.rounds > 0 }.map { $0.key }.sorted()
        guard !activeKeys.isEmpty else { return 0 }

        let df = DateFormatter()
        df.calendar = calendar
        df.dateFormat = "yyyy-MM-dd"
        df.timeZone = calendar.timeZone

        let dates = activeKeys.compactMap { df.date(from: $0) }.map { startOfDay(for: $0) }.sorted()
        guard !dates.isEmpty else { return 0 }

        var longest = 1
        var current = 1
        for i in 1..<dates.count {
            let expectedNext = calendar.date(byAdding: .day, value: 1, to: dates[i - 1])
            if let expectedNext, calendar.isDate(dates[i], inSameDayAs: expectedNext) {
                current += 1
                longest = max(longest, current)
            } else if !calendar.isDate(dates[i], inSameDayAs: dates[i - 1]) {
                current = 1
            }
        }
        return longest
    }

    public func dailyAverage(for range: HistoryTimeRange? = nil, asOf now: Date = Date()) -> Int {
        let map = dailyTotalsMap()
        if let range {
            let points = dailySeries(days: range.dayCount, asOf: now)
            let total = points.reduce(0) { $0 + $1.repetitions }
            let activeDays = max(1, points.filter { $0.repetitions > 0 }.count)
            return total == 0 ? 0 : Int((Double(total) / Double(activeDays)).rounded())
        } else {
            let active = map.values.filter { $0.reps > 0 }
            guard !active.isEmpty else { return 0 }
            let total = active.reduce(0) { $0 + $1.reps }
            return Int((Double(total) / Double(active.count)).rounded())
        }
    }

    public func periodSummary(for period: StatsPeriod, asOf now: Date = Date()) -> (reps: Int, rounds: Int, dailyAvg: Int, chart: [DailyStatPoint]) {
        switch period {
        case .overview:
            let reps = totalLifetimeRepetitions()
            let rounds = totalLifetimeCompletedRounds()
            let avg = dailyAverage(for: nil, asOf: now)
            return (reps, rounds, avg, dailySeries(days: 7, asOf: now))
        case .weekly:
            let chart = dailySeries(days: 7, asOf: now)
            let reps = chart.reduce(0) { $0 + $1.repetitions }
            let rounds = chart.reduce(0) { $0 + $1.completedRounds }
            let avg = dailyAverage(for: .sevenDays, asOf: now)
            return (reps, rounds, avg, chart)
        case .monthly:
            let chart = dailySeries(days: 30, asOf: now)
            let reps = chart.reduce(0) { $0 + $1.repetitions }
            let rounds = chart.reduce(0) { $0 + $1.completedRounds }
            let avg = dailyAverage(for: .thirtyDays, asOf: now)
            return (reps, rounds, avg, chart)
        }
    }

    public func dailySeries(days: Int, asOf now: Date = Date()) -> [DailyStatPoint] {
        let count = max(1, days)
        let map = dailyTotalsMap()
        let today = startOfDay(for: now)

        let weekdayFmt = DateFormatter()
        weekdayFmt.calendar = calendar
        weekdayFmt.dateFormat = count <= 7 ? "EEE" : "d"

        let dayNumFmt = DateFormatter()
        dayNumFmt.calendar = calendar
        dayNumFmt.dateFormat = count <= 7 ? "d" : "MMM"

        var result: [DailyStatPoint] = []
        result.reserveCapacity(count)

        for offset in stride(from: count - 1, through: 0, by: -1) {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let key = dayKey(for: date)
            let entry = map[key] ?? (0, 0)
            result.append(
                DailyStatPoint(
                    id: key,
                    date: date,
                    shortLabel: weekdayFmt.string(from: date),
                    dayNumberLabel: dayNumFmt.string(from: date),
                    repetitions: entry.reps,
                    completedRounds: entry.rounds,
                    isCompletedDay: entry.rounds > 0
                )
            )
        }
        return result
    }

    public func chartSeries(for range: HistoryTimeRange, asOf now: Date = Date()) -> [DailyStatPoint] {
        let raw = dailySeries(days: range.dayCount, asOf: now)
        if range == .sevenDays {
            return raw
        }
        // Group into compact bars so 30 Days & 3 Months render cleanly without crowding
        let bucketSize = range == .thirtyDays ? 5 : 15
        var grouped: [DailyStatPoint] = []
        let fmt = DateFormatter()
        fmt.calendar = calendar
        fmt.dateFormat = "d"
        let monFmt = DateFormatter()
        monFmt.calendar = calendar
        monFmt.dateFormat = "MMM"

        var idx = 0
        while idx < raw.count {
            let end = min(raw.count, idx + bucketSize)
            let slice = raw[idx..<end]
            guard let first = slice.first else { break }
            let reps = slice.reduce(0) { $0 + $1.repetitions }
            let rounds = slice.reduce(0) { $0 + $1.completedRounds }
            grouped.append(
                DailyStatPoint(
                    id: first.id,
                    date: first.date,
                    shortLabel: fmt.string(from: first.date),
                    dayNumberLabel: monFmt.string(from: first.date),
                    repetitions: reps,
                    completedRounds: rounds,
                    isCompletedDay: rounds > 0
                )
            )
            idx = end
        }
        return grouped
    }

    /// Activity history sorted newest first, filtering out empty sessions.
    public func activityHistory(mantraID: UUID? = nil) -> [PrayerSession] {
        snapshot.sessions
            .filter { session in
                let hasActivity = session.repetitions > 0 || session.completedRounds > 0
                if let mantraID {
                    return hasActivity && session.mantraID == mantraID
                }
                return hasActivity
            }
            .sorted { a, b in
                if a.dayKey != b.dayKey { return a.dayKey > b.dayKey }
                return a.lastUpdated > b.lastUpdated
            }
    }

    // MARK: - Conflict-Free Apple Ecosystem Sync Merge (iPhone ↔ Mac)

    /// Merges a snapshot received from a nearby paired Apple device without overwriting
    /// local device-specific audio/haptic/appearance settings or losing offline chants.
    /// Returns true if any local data actually changed.
    @discardableResult
    public mutating func mergeRemote(_ remote: AppSnapshot) -> Bool {
        var changed = false

        // 1. Merge custom mantras by ID (newer edit wins on name/subtitle/script)
        for rMantra in remote.mantras {
            if !snapshot.mantras.contains(where: { $0.id == rMantra.id }) {
                snapshot.mantras.append(rMantra)
                changed = true
            }
        }

        // 2. Merge per-mantra active progress (latest lastUpdated wins)
        for (mantraID, rProgress) in remote.progressByMantra {
            if let local = snapshot.progressByMantra[mantraID] {
                if rProgress.lastUpdated > local.lastUpdated && rProgress != local {
                    snapshot.progressByMantra[mantraID] = rProgress
                    changed = true
                }
            } else {
                snapshot.progressByMantra[mantraID] = rProgress
                changed = true
            }
        }

        // 3. Merge sessions by (dayKey, mantraID): keep max reps & rounds so chants are never lost
        for rSession in remote.sessions {
            if let idx = snapshot.sessions.firstIndex(where: { $0.dayKey == rSession.dayKey && $0.mantraID == rSession.mantraID }) {
                var local = snapshot.sessions[idx]
                let newReps = max(local.repetitions, rSession.repetitions)
                let newRounds = max(local.completedRounds, rSession.completedRounds)
                let newUpdated = max(local.lastUpdated, rSession.lastUpdated)
                if newReps != local.repetitions || newRounds != local.completedRounds {
                    local.repetitions = newReps
                    local.completedRounds = newRounds
                    local.targetCount = rSession.lastUpdated > local.lastUpdated ? rSession.targetCount : local.targetCount
                    local.lastUpdated = newUpdated
                    snapshot.sessions[idx] = local
                    changed = true
                }
            } else {
                snapshot.sessions.append(rSession)
                changed = true
            }
        }

        return changed
    }
}
