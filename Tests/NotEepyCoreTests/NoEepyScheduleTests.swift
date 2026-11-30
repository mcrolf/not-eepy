import Foundation
import Testing
@testable import NotEepyCore

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/New_York")!
    return calendar
}()

/// 2026-11-30 is a Monday.
private func date(day: Int = 30, month: Int = 11, _ hour: Int, _ minute: Int = 0) -> Date {
    calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
}

private func window(_ start: Int, _ end: Int, _ days: Set<Weekday>, enabled: Bool = true) -> NoEepyWindow {
    NoEepyWindow(start: ClockTime(hour: start, minute: 0), end: ClockTime(hour: end, minute: 0), days: days, isEnabled: enabled)
}

@Suite struct NoEepyWindowTests {
    @Test func containsTimeInsideWindowOnMatchingDay() {
        let occurrence = window(9, 17, [.monday]).occurrence(containing: date(12), calendar: calendar)
        #expect(occurrence == DateInterval(start: date(9), end: date(17)))
    }

    @Test func excludesEndInstantAndOtherDays() {
        #expect(window(9, 17, [.monday]).occurrence(containing: date(17), calendar: calendar) == nil)
        #expect(window(9, 17, [.tuesday]).occurrence(containing: date(12), calendar: calendar) == nil)
    }

    @Test func disabledWindowNeverContainsTime() {
        #expect(window(9, 17, [.monday], enabled: false).occurrence(containing: date(12), calendar: calendar) == nil)
    }

    @Test func overnightWindowBelongsToStartDay() {
        let overnight = window(22, 2, [.sunday])
        // Monday 01:00 is inside Sunday's 22:00 to 02:00 window.
        #expect(overnight.occurrence(containing: date(1), calendar: calendar)?.end == date(2))
        // Monday 23:00 is not, because the window does not run on Monday.
        #expect(overnight.occurrence(containing: date(23), calendar: calendar) == nil)
    }
}

@Suite struct NoEepyScheduleTests {
    @Test func reportsNilOutsideAllWindows() {
        let schedule = NoEepySchedule(windows: [window(9, 17, [.monday])])
        #expect(schedule.awakeUntil(at: date(8), calendar: calendar) == nil)
    }

    @Test func chainsBackToBackWindows() {
        let schedule = NoEepySchedule(windows: [window(9, 12, [.monday]), window(12, 15, [.monday]), window(14, 18, [.monday])])
        #expect(schedule.awakeUntil(at: date(10), calendar: calendar) == date(18))
    }

    @Test func doesNotChainAcrossGaps() {
        let schedule = NoEepySchedule(windows: [window(9, 12, [.monday]), window(13, 15, [.monday])])
        #expect(schedule.awakeUntil(at: date(10), calendar: calendar) == date(12))
    }
}

@Suite struct AwakeStatusTests {
    let schedule = NoEepySchedule(windows: [window(9, 17, [.monday])])

    @Test func laterEndWins() {
        let shortTimer = AwakeStatus.resolve(timerEnd: date(13), schedule: schedule, now: date(12), calendar: calendar)
        #expect(shortTimer == AwakeStatus(reason: .noEepyWindow, until: date(17)))
        let longTimer = AwakeStatus.resolve(timerEnd: date(18), schedule: schedule, now: date(12), calendar: calendar)
        #expect(longTimer == AwakeStatus(reason: .timer, until: date(18)))
    }

    @Test func expiredTimerIsIgnored() {
        #expect(AwakeStatus.resolve(timerEnd: date(7), schedule: schedule, now: date(8), calendar: calendar) == nil)
    }
}
