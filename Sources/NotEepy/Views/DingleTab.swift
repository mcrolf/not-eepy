import SwiftUI
import NotEepyCore

struct DingleTab: View {
    @Bindable var model: AppModel

    private var dingle: Binding<DingleSettings> { $model.settings.dingle }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: dingle.isEnabled) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Dingle").font(.headline)
                    Text("When you've been idle for the interval below, not-eepy jiggles the mouse so the screen stays on and you show as active.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .toggleStyle(TrailingSwitchToggleStyle())

            intervalSection
            modeSection

            if model.settings.dingle.mode == .nudge && !model.hasAccessibilityAccess {
                accessibilityWarning
            }
            if let last = model.lastDingle, model.settings.dingle.isEnabled {
                Text("Last dingle at \(last.formatted(date: .omitted, time: .standard))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var intervalSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Every").font(.headline)
                Text(DurationText.clock(model.settings.dingle.interval))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 6) {
                ForEach(DingleSettings.presetIntervals, id: \.self) { interval in
                    let isSelected = model.settings.dingle.interval == interval
                    Button { dingle.wrappedValue.interval = interval } label: {
                        Text(Self.presetLabel(interval))
                            .foregroundStyle(isSelected ? Theme.onAccent : Color.primary)
                    }
                    .buttonStyle(.bordered)
                    .background(isSelected ? Theme.accent : .clear, in: RoundedRectangle(cornerRadius: 6))
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
            DurationField(label: "Custom interval", actionTitle: "Set", minimum: DingleSettings.minimumInterval) {
                dingle.wrappedValue.interval = $0
            }
        }
    }

    private var modeSection: some View {
        Picker("Style", selection: dingle.mode) {
            VStack(alignment: .leading) {
                Text("Nudge the cursor")
                Text("Moves it 1 px and back. Monitoring software sees it. Needs Accessibility access.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tag(DingleMode.nudge)
            VStack(alignment: .leading) {
                Text("Invisible")
                Text("Tells macOS you're active without moving the cursor. Monitoring software may not notice.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tag(DingleMode.invisible)
        }
        .pickerStyle(.radioGroup)
    }

    private var accessibilityWarning: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text("Nudge needs Accessibility access. Until you allow it, the dingle runs in invisible style.")
                    .font(.caption)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Allow Accessibility Access…") { model.requestAccessibilityAccess() }
                    .controlSize(.small)
            }
        }
        .padding(8)
        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
    }

    private static func presetLabel(_ interval: TimeInterval) -> String {
        interval < 60 ? "\(Int(interval)) s" : "\(Int(interval / 60)) min"
    }
}
