import Foundation

/// A wall-clock time of day with minute precision, independent of any date.
public struct ClockTime: Codable, Hashable, Comparable, Sendable {
    public static let minutesPerDay = 24 * 60

    public let minutesSinceMidnight: Int

    public init(hour: Int, minute: Int) {
        let total = hour * 60 + minute
        minutesSinceMidnight = ((total % Self.minutesPerDay) + Self.minutesPerDay) % Self.minutesPerDay
    }

    public var hour: Int { minutesSinceMidnight / 60 }
    public var minute: Int { minutesSinceMidnight % 60 }

    public static func < (lhs: ClockTime, rhs: ClockTime) -> Bool {
        lhs.minutesSinceMidnight < rhs.minutesSinceMidnight
    }

    /// This time of day on the calendar day that contains `day`.
    public func date(onDayOf day: Date, calendar: Calendar) -> Date {
        let midnight = calendar.startOfDay(for: day)
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: midnight)
            ?? midnight.addingTimeInterval(TimeInterval(minutesSinceMidnight * 60))
    }

    public init(of date: Date, calendar: Calendar) {
        let parts = calendar.dateComponents([.hour, .minute], from: date)
        self.init(hour: parts.hour ?? 0, minute: parts.minute ?? 0)
    }
}
