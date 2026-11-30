import Foundation
import Observation
import NotEepyCore

/// The single source of truth for what not-eepy is doing right now.
///
/// Every second it recomputes the awake status from the timer and the
/// no-eepy windows, then starts or stops caffeinate to match.
@MainActor
@Observable
final class AppModel {
    var settings: NotEepySettings {
        didSet {
            guard settings != oldValue else { return }
            store.save(settings)
            sync()
        }
    }

    private(set) var timerEnd: Date?
    private(set) var now = Date()
    private(set) var hasAccessibilityAccess = Dingler.hasAccessibilityAccess
    private(set) var lastDingle: Date?
    var launchAtLoginError: String?

    /// Called after every sync so the menu bar can redraw.
    @ObservationIgnored var onSync: (() -> Void)?

    @ObservationIgnored private let store: SettingsStore
    @ObservationIgnored private let caffeinator = Caffeinator()
    @ObservationIgnored private let dingler = Dingler()
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private let calendar = Calendar.current

    init(store: SettingsStore) {
        self.store = store
        settings = store.load()
    }

    // MARK: Status

    var awakeStatus: AwakeStatus? {
        AwakeStatus.resolve(timerEnd: timerEnd, schedule: settings.schedule, now: now, calendar: calendar)
    }

    /// True while caffeinate or the dingle is keeping the Mac or its screen awake.
    var isAwake: Bool { awakeStatus != nil || settings.dingle.isEnabled }

    var remaining: TimeInterval? { awakeStatus.map { $0.until.timeIntervalSince(now) } }

    var caffeinateError: String? { caffeinator.lastError }

    // MARK: Lifecycle

    func start() {
        let ticker = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(ticker, forMode: .common)
        self.ticker = ticker
        sync()
    }

    func shutDown() {
        ticker?.invalidate()
        caffeinator.allowSleep()
        dingler.stop()
    }

    // MARK: Timer

    func startTimer(for duration: TimeInterval) {
        now = Date()
        timerEnd = now.addingTimeInterval(duration)
        sync()
    }

    func stopTimer() {
        timerEnd = nil
        sync()
    }

    // MARK: No-eepy windows

    func addNoEepyWindow() {
        settings.noEepyWindows.append(.workday())
    }

    func removeNoEepyWindow(id: NoEepyWindow.ID) {
        settings.noEepyWindows.removeAll { $0.id == id }
    }

    // MARK: Dingle

    func requestAccessibilityAccess() {
        Dingler.requestAccessibilityAccess()
    }

    // MARK: Syncing

    private func tick() {
        now = Date()
        let access = Dingler.hasAccessibilityAccess
        if access != hasAccessibilityAccess { hasAccessibilityAccess = access }
        if dingler.lastDingle != lastDingle { lastDingle = dingler.lastDingle }
        sync()
    }

    private func sync() {
        if let end = timerEnd, end <= now { timerEnd = nil }
        if awakeStatus != nil {
            caffeinator.keepAwake(includingDisplay: settings.keepsDisplayAwake)
        } else {
            caffeinator.allowSleep()
        }
        dingler.apply(settings.dingle)
        onSync?()
    }
}
