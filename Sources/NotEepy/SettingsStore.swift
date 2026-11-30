import Foundation
import NotEepyCore

/// Persists `NotEepySettings` as JSON in user defaults.
struct SettingsStore {
    private static let key = "settings"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> NotEepySettings {
        guard let data = defaults.data(forKey: Self.key) else { return NotEepySettings() }
        do {
            return try JSONDecoder().decode(NotEepySettings.self, from: data)
        } catch {
            NSLog("not-eepy: could not read saved settings, using defaults: \(error)")
            return NotEepySettings()
        }
    }

    func save(_ settings: NotEepySettings) {
        do {
            defaults.set(try JSONEncoder().encode(settings), forKey: Self.key)
        } catch {
            NSLog("not-eepy: could not save settings: \(error)")
        }
    }
}
