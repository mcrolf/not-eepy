import SwiftUI
import NotEepyCore

struct SettingsTab: View {
    @Bindable var model: AppModel
    @State private var opensAtLogin = LaunchAtLogin.isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Show countdown in menu bar", isOn: $model.settings.showsCountdownInMenuBar)

            Toggle(isOn: $model.settings.keepsDisplayAwake) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Keep display on while awake")
                    Text("Without this, your Mac stays awake but the display can still turn off.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Toggle("Open at login", isOn: $opensAtLogin)
                .onChange(of: opensAtLogin) { _, enabled in
                    model.launchAtLoginError = LaunchAtLogin.setEnabled(enabled)
                    opensAtLogin = LaunchAtLogin.isEnabled
                }

            if let error = model.launchAtLoginError ?? model.caffeinateError {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .toggleStyle(TrailingSwitchToggleStyle())
    }
}
