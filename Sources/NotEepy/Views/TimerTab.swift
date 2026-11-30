import SwiftUI
import NotEepyCore

struct TimerTab: View {
    let model: AppModel

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let end = model.timerEnd {
                runningTimer(until: end)
            }

            Text("Stay awake for")
                .font(.headline)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(NotEepySettings.timerPresetMinutes, id: \.self) { minutes in
                    Button { model.startTimer(for: TimeInterval(minutes * 60)) } label: {
                        Text("\(minutes) min").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .accessibilityLabel("Stay awake for \(minutes) minutes")
                }
            }

            Text("Custom time")
                .font(.headline)
            DurationField(label: "Custom time", actionTitle: "Start") { model.startTimer(for: $0) }
        }
    }

    private func runningTimer(until end: Date) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(DurationText.countdown(end.timeIntervalSince(model.now)))
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                Text("Ends at \(end.formatted(date: .omitted, time: .shortened))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            Spacer()
            Button("Stop", role: .destructive) { model.stopTimer() }
                .controlSize(.large)
        }
        .padding(10)
        .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8))
    }
}
