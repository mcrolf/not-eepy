import Foundation
import NotEepyCore

/// User-facing descriptions of the current awake status.
@MainActor
enum StatusText {
    static func title(for model: AppModel) -> String {
        model.isAwake ? "Not eepy" : "Eepy"
    }

    static func detail(for model: AppModel) -> String {
        guard let status = model.awakeStatus else {
            return model.settings.dingle.isEnabled
                ? "Dingle is keeping the screen on."
                : "Your Mac can sleep normally."
        }
        switch status.reason {
        case .timer:
            return "Timer: \(DurationText.countdown(model.remaining ?? 0)) left"
        case .noEepyWindow:
            return "No-eepy window until \(status.until.formatted(date: .omitted, time: .shortened))"
        }
    }

    static func accessibilitySummary(for model: AppModel) -> String {
        "not-eepy. \(title(for: model)). \(detail(for: model))"
    }
}
