import Foundation

/// Reading and writing durations as `hh:mm:ss` text.
public enum DurationText {
    public static let maxHours = 99

    /// Parses `hh:mm:ss`, `mm:ss`, or a bare number of minutes. Returns nil for
    /// malformed text, out-of-range parts, or a zero duration.
    public static func parse(_ text: String) -> TimeInterval? {
        let parts = text.trimmingCharacters(in: .whitespaces).split(separator: ":", omittingEmptySubsequences: false)
        let numbers = parts.map { Int($0.trimmingCharacters(in: .whitespaces)) }
        guard !numbers.isEmpty, numbers.allSatisfy({ $0 != nil && $0! >= 0 }) else { return nil }
        let values = numbers.compactMap { $0 }

        let hours: Int, minutes: Int, seconds: Int
        switch values.count {
        case 3: (hours, minutes, seconds) = (values[0], values[1], values[2])
        case 2: (hours, minutes, seconds) = (0, values[0], values[1])
        case 1: (hours, minutes, seconds) = (0, values[0], 0)
        default: return nil
        }

        let isBareMinutes = values.count == 1
        guard seconds < 60, hours <= maxHours, isBareMinutes || values.count == 2 || minutes < 60 else { return nil }
        let total = TimeInterval(hours * 3600 + minutes * 60 + seconds)
        guard total > 0, total <= TimeInterval((maxHours + 1) * 3600) else { return nil }
        return total
    }

    /// Formats a duration as a clock-style countdown: `1:05:09` or `5:09`.
    public static func countdown(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded(.up)))
        let hours = total / 3600, minutes = (total % 3600) / 60, seconds = total % 60
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%d:%02d", minutes, seconds)
    }

    /// Formats a duration as `hh:mm:ss`, the same shape `parse` accepts.
    public static func clock(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded()))
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }
}
