import Foundation

/// Owns the `/usr/bin/caffeinate` process that keeps the Mac awake.
///
/// `-w <our pid>` makes caffeinate exit on its own if not-eepy quits or crashes,
/// so the Mac is never left stuck awake.
@MainActor
final class Caffeinator {
    private static let executable = URL(fileURLWithPath: "/usr/bin/caffeinate")

    private var process: Process?
    private var runningWithDisplayAwake = false
    private(set) var lastError: String?

    var isRunning: Bool { process?.isRunning == true }

    func keepAwake(includingDisplay: Bool) {
        if isRunning, runningWithDisplayAwake == includingDisplay { return }
        allowSleep()
        launch(includingDisplay: includingDisplay)
    }

    func allowSleep() {
        guard let process else { return }
        self.process = nil
        if process.isRunning { process.terminate() }
    }

    private func launch(includingDisplay: Bool) {
        let process = Process()
        process.executableURL = Self.executable
        process.arguments = Self.arguments(includingDisplay: includingDisplay)
        do {
            try process.run()
            self.process = process
            runningWithDisplayAwake = includingDisplay
            lastError = nil
        } catch {
            lastError = "Could not start caffeinate: \(error.localizedDescription)"
        }
    }

    /// `-i` idle sleep, `-m` disk sleep, `-s` system sleep on AC power, `-d` display sleep.
    private static func arguments(includingDisplay: Bool) -> [String] {
        var flags = "-ims"
        if includingDisplay { flags += "d" }
        return [flags, "-w", String(ProcessInfo.processInfo.processIdentifier)]
    }
}
