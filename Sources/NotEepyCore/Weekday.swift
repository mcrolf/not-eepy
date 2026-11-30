import Foundation

/// A day of the week, using `Calendar`'s numbering (Sunday = 1).
public enum Weekday: Int, Codable, CaseIterable, Sendable, Identifiable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    public var id: Int { rawValue }

    /// Monday-first order used throughout the UI.
    public static let displayOrder: [Weekday] = [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday]
    public static let weekdays: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]

    public init(of date: Date, calendar: Calendar) {
        self = Weekday(rawValue: calendar.component(.weekday, from: date)) ?? .sunday
    }

    public var name: String {
        Calendar.current.weekdaySymbols[rawValue - 1]
    }

    public var initial: String {
        Calendar.current.veryShortWeekdaySymbols[rawValue - 1]
    }

    public var shortName: String {
        Calendar.current.shortWeekdaySymbols[rawValue - 1]
    }
}
