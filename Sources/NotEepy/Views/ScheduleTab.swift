import SwiftUI
import NotEepyCore

struct ScheduleTab: View {
    @Bindable var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            WeekStrip(windows: model.settings.noEepyWindows, now: model.now)

            if model.settings.noEepyWindows.isEmpty {
                Text("No windows yet. Add one to keep your Mac awake at set times each week.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach($model.settings.noEepyWindows) { $window in
                            NoEepyWindowRow(window: $window) { model.removeNoEepyWindow(id: window.id) }
                        }
                    }
                }
                .frame(maxHeight: 260)
            }

            Button {
                model.addNoEepyWindow()
            } label: {
                Label("Add no-eepy window", systemImage: "plus")
            }
        }
    }
}

private struct NoEepyWindowRow: View {
    @Binding var window: NoEepyWindow
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Toggle("On", isOn: $window.isEnabled)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
                    .accessibilityLabel("Window enabled")
                DatePicker("Start", selection: clockBinding(\.start), displayedComponents: .hourAndMinute)
                    .labelsHidden()
                Text("to").foregroundStyle(.secondary)
                DatePicker("End", selection: clockBinding(\.end), displayedComponents: .hourAndMinute)
                    .labelsHidden()
                Spacer(minLength: 0)
                Button(role: .destructive, action: onDelete) {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .help("Delete window")
                .accessibilityLabel("Delete window")
            }
            DayChips(days: $window.days)
            if window.spansMidnight {
                Text("Runs past midnight into the next day.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
    }

    private func clockBinding(_ keyPath: WritableKeyPath<NoEepyWindow, ClockTime>) -> Binding<Date> {
        Binding(
            get: { window[keyPath: keyPath].date(onDayOf: Date(), calendar: .current) },
            set: { window[keyPath: keyPath] = ClockTime(of: $0, calendar: .current) }
        )
    }
}

private struct DayChips: View {
    @Binding var days: Set<Weekday>

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Weekday.displayOrder) { day in
                let isOn = days.contains(day)
                Button {
                    if isOn { days.remove(day) } else { days.insert(day) }
                } label: {
                    Text(day.shortName)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 24)
                        .foregroundStyle(isOn ? Theme.onAccent : Color.primary)
                        .background(isOn ? Theme.accent : Color.secondary.opacity(0.15),
                                    in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
                .help(day.name)
                .accessibilityLabel(day.name)
                .accessibilityValue(isOn ? "Included" : "Not included")
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }
}
