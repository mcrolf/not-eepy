import AppKit
import ApplicationServices
import IOKit.pwr_mgt
import NotEepyCore

/// Runs the dingle: after the user has been idle for the chosen interval, it
/// tells macOS the user is active and, in nudge mode, moves the cursor 1 px and back.
@MainActor
final class Dingler {
    private static let nudgeDistance: CGFloat = 1
    private static let nudgeReturnDelay: Duration = .milliseconds(60)
    /// Any keyboard, mouse, or trackpad event (`kCGAnyInputEventType`).
    private static let anyInputEvent = CGEventType(rawValue: ~0)!

    private var timer: Timer?
    private var settings = DingleSettings()
    private var userActivityAssertion: IOPMAssertionID = 0
    private(set) var lastDingle: Date?

    static var hasAccessibilityAccess: Bool { AXIsProcessTrusted() }

    /// Shows the system prompt that sends the user to Accessibility settings.
    static func requestAccessibilityAccess() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    func apply(_ newSettings: DingleSettings) {
        guard newSettings != settings || (newSettings.isEnabled && timer == nil) else { return }
        settings = newSettings
        timer?.invalidate()
        timer = nil
        guard settings.isEnabled else { return }

        let timer = Timer(timeInterval: settings.interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.dingleIfIdle() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        apply(DingleSettings())
    }

    private func dingleIfIdle() {
        let idleSeconds = CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: Self.anyInputEvent)
        // Real input already keeps the screen on; only dingle once the user has gone quiet.
        guard idleSeconds >= settings.interval * 0.9 else { return }

        declareUserActivity()
        if settings.mode == .nudge, Self.hasAccessibilityAccess {
            nudgeCursor()
        }
        lastDingle = Date()
    }

    private func declareUserActivity() {
        IOPMAssertionDeclareUserActivity("not-eepy dingle" as CFString, kIOPMUserActiveLocal, &userActivityAssertion)
    }

    private func nudgeCursor() {
        guard let origin = CGEvent(source: nil)?.location else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        postMouseMove(to: CGPoint(x: origin.x + Self.nudgeDistance, y: origin.y), source: source)
        Task { @MainActor in
            try? await Task.sleep(for: Self.nudgeReturnDelay)
            self.postMouseMove(to: origin, source: source)
        }
    }

    private func postMouseMove(to point: CGPoint, source: CGEventSource?) {
        CGEvent(mouseEventSource: source, mouseType: .mouseMoved, mouseCursorPosition: point, mouseButton: .left)?
            .post(tap: .cghidEventTap)
    }
}
