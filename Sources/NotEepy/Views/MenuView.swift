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
                    .controlSize(.small)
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
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(StatusText.title(for: model))
                    .font(.system(.title, design: .rounded, weight: .bold))
                Text(StatusText.detail(for: model))
                    .font(.callout)
                    .monospacedDigit()
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(.white)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            Image(nsImage: model.isAwake ? MascotImages.awake : MascotImages.eepy)
                .resizable()
                .interpolation(.high)
                .frame(width: 82, height: 82)
                .accessibilityHidden(true)
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.vertical, 2)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(LinearGradient(colors: [Theme.midnight, Theme.plum],
                                     startPoint: .leading, endPoint: .trailing))
        }
    }
}
