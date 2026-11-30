import Foundation

/// Why and until when the Mac is being kept awake.
public struct AwakeStatus: Equatable, Sendable {
    public enum Reason: Equatable, Sendable {
        case timer
        case noEepyWindow
    }

    public let reason: Reason
    public let until: Date

    public init(reason: Reason, until: Date) {
        self.reason = reason
        self.until = until
    }

    /// Combines a running timer and the schedule. The later end wins, so the
    /// status never reports an earlier end than the Mac will actually stay awake.
    public static func resolve(
        timerEnd: Date?,
        schedule: NoEepySchedule,
        now: Date,
        calendar: Calendar
    ) -> AwakeStatus? {
        let timer = timerEnd.flatMap { $0 > now ? AwakeStatus(reason: .timer, until: $0) : nil }
        let window = schedule.awakeUntil(at: now, calendar: calendar).map { AwakeStatus(reason: .noEepyWindow, until: $0) }
        return [timer, window].compactMap { $0 }.max { $0.until < $1.until }
    }
}
