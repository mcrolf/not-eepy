import Foundation

public enum DingleMode: String, Codable, CaseIterable, Sendable {
    /// Posts a real 1 px mouse move and back. Needs Accessibility access.
    case nudge
    /// Only declares user activity to macOS; the cursor never moves.
    case invisible
}

public struct DingleSettings: Codable, Equatable, Sendable {
    public static let minimumInterval: TimeInterval = 5
    public static let presetIntervals: [TimeInterval] = [30, 60, 120, 300, 600]

    public var isEnabled = false
    public var interval: TimeInterval = 60
    public var mode: DingleMode = .nudge

    public init() {}

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? isEnabled
        interval = max(Self.minimumInterval, try container.decodeIfPresent(TimeInterval.self, forKey: .interval) ?? interval)
        mode = try container.decodeIfPresent(DingleMode.self, forKey: .mode) ?? mode
    }
}

/// Everything the user configures, persisted between launches.
public struct NotEepySettings: Codable, Equatable, Sendable {
    public static let timerPresetMinutes = Array(stride(from: 5, through: 30, by: 5))

    public var noEepyWindows: [NoEepyWindow] = []
    public var dingle = DingleSettings()
    public var showsCountdownInMenuBar = true
    public var keepsDisplayAwake = false

    public init() {}

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        noEepyWindows = try container.decodeIfPresent([NoEepyWindow].self, forKey: .noEepyWindows) ?? noEepyWindows
        dingle = try container.decodeIfPresent(DingleSettings.self, forKey: .dingle) ?? dingle
        showsCountdownInMenuBar = try container.decodeIfPresent(Bool.self, forKey: .showsCountdownInMenuBar) ?? showsCountdownInMenuBar
        keepsDisplayAwake = try container.decodeIfPresent(Bool.self, forKey: .keepsDisplayAwake) ?? keepsDisplayAwake
    }

    public var schedule: NoEepySchedule { NoEepySchedule(windows: noEepyWindows) }
}
