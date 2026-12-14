import SwiftUI
import NotEepyCore

/// A read-only week view: one row per day, shaded where no-eepy windows run.
struct WeekStrip: View {
    let windows: [NoEepyWindow]
    let now: Date

    private let calendar = Calendar.current
    private let rowHeight: CGFloat = 12

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            ForEach(Weekday.displayOrder) { day in
                HStack(spacing: 6) {
                    Text(day.shortName)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(width: 28, alignment: .leading)
                    GeometryReader { geometry in
                        dayBar(for: day, width: geometry.size.width)
                    }
                    .frame(height: rowHeight)
                }
            }
            HStack(spacing: 0) {
                Spacer().frame(width: 34)
                ForEach(["12a", "6a", "12p", "6p"], id: \.self) { label in
                    Text(label).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Week overview")
        .accessibilityValue(summary)
    }

    private func dayBar(for day: Weekday, width: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3).fill(Color.secondary.opacity(0.15))
            ForEach(segments(on: day), id: \.self) { segment in
                RoundedRectangle(cornerRadius: 3)
                    .fill(Theme.accent)
                    .frame(width: max(2, width * segment.length), height: rowHeight)
                    .offset(x: width * segment.start)
            }
            if Weekday(of: now, calendar: calendar) == day {
                Rectangle()
                    .fill(Color.primary)
                    .frame(width: 2, height: rowHeight + 2)
                    .offset(x: width * fractionOfDay(ClockTime(of: now, calendar: calendar)))
            }
        }
    }

    /// Portions of `day` covered by windows, as fractions of the day.
    /// Overnight windows contribute their tail to the following day's row.
    private func segments(on day: Weekday) -> [DaySegment] {
        let previousDay = Weekday(rawValue: (day.rawValue + 5) % 7 + 1)!
        return windows.filter(\.isEnabled).flatMap { window -> [DaySegment] in
            var result: [DaySegment] = []
            if window.days.contains(day) {
                let end = window.spansMidnight ? 1 : fractionOfDay(window.end)
                result.append(DaySegment(start: fractionOfDay(window.start), end: end))
            }
            if window.spansMidnight, window.days.contains(previousDay), window.end.minutesSinceMidnight > 0 {
                result.append(DaySegment(start: 0, end: fractionOfDay(window.end)))
            }
            return result
        }
    }

    private func fractionOfDay(_ time: ClockTime) -> CGFloat {
        CGFloat(time.minutesSinceMidnight) / CGFloat(ClockTime.minutesPerDay)
    }

    private var summary: String {
        let active = windows.filter(\.isEnabled)
        guard !active.isEmpty else { return "No no-eepy windows" }
        return active.map { window in
            let days = Weekday.displayOrder.filter(window.days.contains).map(\.shortName).joined(separator: ", ")
            return "\(format(window.start)) to \(format(window.end)) on \(days.isEmpty ? "no days" : days)"
        }.joined(separator: "; ")
    }

    private func format(_ time: ClockTime) -> String {
        time.date(onDayOf: now, calendar: calendar).formatted(date: .omitted, time: .shortened)
    }
}

private struct DaySegment: Hashable {
    let start: CGFloat
    let end: CGFloat
    var length: CGFloat { end - start }
}
