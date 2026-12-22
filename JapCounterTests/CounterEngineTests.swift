import Foundation

@main
struct TestRunner {
    static var passed = 0
    static var failed = 0

    static func check(_ condition: @autoclosure () -> Bool, _ name: String) {
        if condition() {
            passed += 1
        } else {
            failed += 1
            print("FAIL: \(name)")
        }
    }

    static func main() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!

        func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 10) -> Date {
            cal.date(from: DateComponents(year: y, month: m, day: d, hour: h))!
        }

        let d1 = day(2026, 12, 18)
        let d2 = day(2026, 12, 19)
        let d3 = day(2026, 12, 20)
        let d4 = day(2026, 12, 21)
        let d5 = day(2026, 12, 22)

        // 1. Default state & count 0 -> 108
        var engine = CounterEngine(snapshot: AppSnapshot(), calendar: cal)
        check(engine.currentCount == 0, "initial count is 0")
        check(engine.currentTarget == 108, "default target is 108")
        check(engine.remainingCount == 108, "initial remaining is 108")
        check(engine.completionPercentage == 0, "initial percentage is 0")
        check(!engine.undo(now: d5), "undo at 0 returns false and never goes negative")
        check(engine.currentCount == 0, "count stays 0 after undo at 0")

        var completedCount = 0
        for i in 1...108 {
            let res = engine.increment(now: d5)
            if i < 108 {
                check(res.completedRound == nil, "no completion before 108 (step \(i))")
            } else {
                check(res.completedRound != nil, "completion fires at exactly 108")
                check(res.completedRound?.targetCount == 108, "completion target is 108")
                check(res.completedRound?.roundsToday == 1, "rounds today is 1")
                check(res.completedRound?.totalToday == 108, "total today is 108")
                completedCount += 1
            }
        }
        check(completedCount == 1, "exactly one completion event")
        check(engine.currentCount == 108, "count is 108")
        check(engine.remainingCount == 0, "remaining is 0 at 108")
        check(engine.completionPercentage == 100, "percentage is 100 at 108")

        // 2. Undo right after completion reverses round cleanly
        check(engine.undo(now: d5), "undo after 108 returns true")
        check(engine.currentCount == 107, "count reverted to 107")
        check(engine.totalCompletedRounds(on: d5) == 0, "completed round reverted on undo")
        check(engine.totalRepetitions(on: d5) == 107, "today total reverted to 107")
        let resAgain = engine.increment(now: d5)
        check(resAgain.completedRound != nil, "re-completing at 108 triggers completion again")
        check(engine.totalCompletedRounds(on: d5) == 1, "rounds today back to 1")

        // 3. Continue next round preserves previous completed round
        engine.continueNextRound(now: d5)
        check(engine.currentCount == 0, "continue resets active count to 0")
        check(engine.totalCompletedRounds(on: d5) == 1, "previous completed round preserved")
        check(engine.totalRepetitions(on: d5) == 108, "previous repetitions preserved")

        // 4. Rapid tapping (45 taps) & percentage calculation matching reference (45/108 = 42%, 63 remaining)
        for _ in 1...45 {
            engine.increment(now: d5)
        }
        check(engine.currentCount == 45, "rapid 45 taps yield 45")
        check(engine.remainingCount == 63, "remaining at 45/108 is 63")
        check(engine.completionPercentage == 42, "percentage at 45/108 is 42%")
        check(engine.totalRepetitions(on: d5) == 153, "today total is 108+45=153")

        // 5. Reset active counter keeps daily history intact
        engine.resetCurrentCounter(now: d5)
        check(engine.currentCount == 0, "reset sets active count to 0")
        check(engine.totalCompletedRounds(on: d5) == 1, "reset keeps completed rounds")
        check(engine.totalRepetitions(on: d5) == 153, "reset keeps daily total")

        // 6. Custom target & switching mantras preserves per-mantra progress
        let gayatriID = Mantra.defaultGayatriID
        engine.selectMantra(id: gayatriID, now: d5)
        engine.setTarget(11, applyAsDefault: false, now: d5)
        for _ in 1...5 { engine.increment(now: d5) }
        check(engine.currentCount == 5 && engine.currentTarget == 11, "Gayatri progress is 5/11")

        let shivaID = Mantra.defaultOmNamahShivayaID
        engine.selectMantra(id: shivaID, now: d5)
        check(engine.currentCount == 0 && engine.currentTarget == 108, "switching back keeps Shiva target/count")
        for _ in 1...3 { engine.increment(now: d5) }
        engine.selectMantra(id: gayatriID, now: d5)
        check(engine.currentCount == 5 && engine.currentTarget == 11, "switching back restores Gayatri 5/11")

        for _ in 1...6 { engine.increment(now: d5) }
        check(engine.totalCompletedRounds(on: d5) == 2, "completing Gayatri target 11 increments rounds today to 2")

        // 7. Add, edit, delete custom mantra
        let custom = engine.addCustomMantra(name: "Om Mani Padme Hum", subtitle: "Compassion", selectImmediately: true)
        check(custom != nil, "custom mantra created")
        engine.increment(now: d5)
        engine.updateMantra(id: custom!.id, name: "Om Mani Padme Hum!", subtitle: "Peace")
        check(engine.selectedMantra.name == "Om Mani Padme Hum!", "custom mantra updated")
        engine.deleteCustomMantra(id: custom!.id)
        check(engine.selectedMantra.id != custom!.id, "deleting active custom mantra safely switches selection")

        // 8. Multi-day streaks & analytics
        var sEngine = CounterEngine(snapshot: AppSnapshot(), calendar: cal)
        // Day 1 & Day 2 streak (2 days), gap on Day 3? No, let's test consecutive d1, d2, d4, d5
        for _ in 1...108 { sEngine.increment(now: d1) }
        sEngine.continueNextRound(now: d1)
        for _ in 1...108 { sEngine.increment(now: d2) }
        sEngine.continueNextRound(now: d2)
        for _ in 1...108 { sEngine.increment(now: d4) }
        sEngine.continueNextRound(now: d4)
        for _ in 1...54 { sEngine.increment(now: d5) }
        check(sEngine.currentStreak(asOf: d5) == 2, "current streak is 2 days (d4, d5)")
        check(sEngine.longestStreak() == 2, "longest streak is 2 days")
        for _ in 1...108 { sEngine.increment(now: d3) }
        check(sEngine.currentStreak(asOf: d5) == 5, "filling d3 connects 5-day streak")
        check(sEngine.longestStreak() == 5, "longest streak becomes 5 days")
        check(sEngine.totalLifetimeRepetitions() == 486, "lifetime reps = 4*108+54=486")
        check(sEngine.dailySeries(days: 7, asOf: d5).count == 7, "7-day series has 7 entries")
        check(sEngine.chartSeries(for: .thirtyDays, asOf: d5).count == 6, "30-day grouped series has 6 bars")
        check(sEngine.chartSeries(for: .threeMonths, asOf: d5).count == 6, "90-day grouped series has 6 bars")
        check(sEngine.periodSummary(for: .weekly, asOf: d5).reps == 486, "weekly summary matches 486 reps")

        // 9. Haptic frequency logic
        check(HapticFrequency.everyCount.shouldTrigger(for: 1, target: 108), "everyCount fires on 1")
        check(!HapticFrequency.every5.shouldTrigger(for: 3, target: 108), "every5 skips 3")
        check(HapticFrequency.every5.shouldTrigger(for: 10, target: 108), "every5 fires on 10")
        check(!HapticFrequency.every10.shouldTrigger(for: 15, target: 108), "every10 skips 15")
        check(HapticFrequency.every10.shouldTrigger(for: 20, target: 108), "every10 fires on 20")
        check(!HapticFrequency.every108Completion.shouldTrigger(for: 50, target: 108), "every108 skips 50")
        check(HapticFrequency.every108Completion.shouldTrigger(for: 108, target: 108), "every108 fires on 108")
        check(!HapticFrequency.disabled.shouldTrigger(for: 108, target: 108), "disabled never fires")

        // 10. Atomic Persistence round-trip + corrupt primary fallback recovery
        let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("JapCounterTest_\(UUID().uuidString)")
        let pm = PersistenceManager(directory: tmpDir)
        sEngine.snapshot.settings.hapticPattern = .doubleTap
        sEngine.snapshot.settings.selectedCountSound = .templePing
        pm.saveNow(sEngine.snapshot)
        let loaded = pm.load()
        check(loaded.sessions.count == sEngine.snapshot.sessions.count, "persisted session count matches")
        check(loaded.settings.hapticPattern == .doubleTap, "persisted haptic pattern matches")
        check(loaded.settings.selectedCountSound == .templePing, "persisted count sound matches")

        // Save second time to populate backup, then corrupt primary!
        sEngine.increment(now: d5)
        pm.saveNow(sEngine.snapshot)
        let primaryURL = URL(fileURLWithPath: pm.storagePath)
        try? Data("{corrupt json!!!".utf8).write(to: primaryURL)
        let recovered = pm.load()
        check(recovered.sessions.count == sEngine.snapshot.sessions.count, "recovered from backup after corrupt primary")

        // 11. Reset all statistics clears sessions while preserving settings
        sEngine.resetAllStatistics()
        check(sEngine.totalLifetimeRepetitions() == 0, "resetAllStatistics zeroes lifetime reps")
        check(sEngine.snapshot.settings.hapticPattern == .doubleTap, "resetAllStatistics preserves settings")

        try? FileManager.default.removeItem(at: tmpDir)

        print("TESTS COMPLETE: \(passed) passed, \(failed) failed")
        if failed > 0 { exit(1) }
    }
}
