import AppKit
import SwiftUI
import NotEepyCore

struct MenuView: View {
    enum Tab: String, CaseIterable, Identifiable {
        case timer = "Timer"
        case schedule = "Schedule"
        case dingle = "Dingle"
        case settings = "Settings"
        var id: Self { self }
    }

    let model: AppModel
    let updater: Updater
    @State private var tab: Tab = .timer

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            StatusHeader(model: model)
            Picker("Section", selection: $tab) {
                ForEach(Tab.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            Group {
                switch tab {
                case .timer: TimerTab(model: model)
                case .schedule: ScheduleTab(model: model)
                case .dingle: DingleTab(model: model)
                case .settings: SettingsTab(model: model, updater: updater)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Divider()
            HStack {
                Spacer()
                Button("Quit not-eepy") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
        }
        .padding(16)
        .frame(width: Theme.popoverWidth)
        .tint(Theme.accent)
    }
}

private struct StatusHeader: View {
    let model: AppModel

    var body: some View {
        HStack(spacing: 12) {
            Image(nsImage: model.isAwake ? MascotImages.awake : MascotImages.eepy)
                .resizable()
                .interpolation(.high)
                .frame(width: 56, height: 56)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(StatusText.title(for: model))
                    .font(.title3.weight(.semibold))
                Text(StatusText.detail(for: model))
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
        }
    }
}
