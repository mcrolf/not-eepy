import Foundation

/// The set of no-eepy windows, answering whether the Mac must stay awake right now.
public struct NoEepySchedule: Sendable {
    public var windows: [NoEepyWindow]

    public init(windows: [NoEepyWindow]) {
        self.windows = windows
    }

    /// When the current stretch of no-eepy time ends, or nil if no window is active at `date`.
    ///
    /// Back-to-back or overlapping windows count as one stretch.
    public func awakeUntil(at date: Date, calendar: Calendar) -> Date? {
        guard var until = latestEnd(ofWindowsContaining: date, calendar: calendar) else { return nil }
        let maxChainedWindows = windows.count * 2
        for _ in 0..<maxChainedWindows {
            guard let extended = latestEnd(ofWindowsContaining: until, calendar: calendar), extended > until else { break }
            until = extended
        }
        return until
    }

    private func latestEnd(ofWindowsContaining date: Date, calendar: Calendar) -> Date? {
        windows.compactMap { $0.occurrence(containing: date, calendar: calendar)?.end }.max()
    }
}
