import Foundation

/// A recurring stretch of time on chosen days when the Mac must not sleep.
///
/// A window whose end is at or before its start runs past midnight and belongs
/// to the day it starts on (Fri 22:00 to 02:00 ends early Saturday).
public struct NoEepyWindow: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var start: ClockTime
    public var end: ClockTime
    public var days: Set<Weekday>
    public var isEnabled: Bool

    public init(
        id: UUID = UUID(),
        start: ClockTime,
        end: ClockTime,
        days: Set<Weekday>,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.start = start
        self.end = end
        self.days = days
        self.isEnabled = isEnabled
    }

    public static func workday() -> NoEepyWindow {
        NoEepyWindow(start: ClockTime(hour: 9, minute: 0), end: ClockTime(hour: 17, minute: 0), days: Weekday.weekdays)
    }

    public var spansMidnight: Bool { end <= start }

    /// The occurrence of this window that contains `date`, if any.
    public func occurrence(containing date: Date, calendar: Calendar) -> DateInterval? {
        guard isEnabled else { return nil }
        for dayOffset in [0, -1] {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: date),
                  let occurrence = occurrence(startingOnDayOf: day, calendar: calendar),
                  occurrence.start <= date, date < occurrence.end
            else { continue }
            return occurrence
        }
        return nil
    }

    /// The occurrence that starts on the calendar day containing `day`, if the window runs that day.
    public func occurrence(startingOnDayOf day: Date, calendar: Calendar) -> DateInterval? {
        guard days.contains(Weekday(of: day, calendar: calendar)) else { return nil }
        let startDate = start.date(onDayOf: day, calendar: calendar)
        let endDay = spansMidnight ? calendar.date(byAdding: .day, value: 1, to: day) ?? day : day
        let endDate = end.date(onDayOf: endDay, calendar: calendar)
        guard endDate > startDate else { return nil }
        return DateInterval(start: startDate, end: endDate)
    }
}
