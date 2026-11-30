import SwiftUI
import NotEepyCore

/// A text field for an `hh:mm:ss` duration with a submit button and inline validation.
struct DurationField: View {
    let label: String
    let actionTitle: String
    var minimum: TimeInterval = 1
    let onSubmit: (TimeInterval) -> Void

    @State private var text = ""

    private var duration: TimeInterval? {
        DurationText.parse(text).flatMap { $0 >= minimum ? $0 : nil }
    }

    private var showsError: Bool { !text.isEmpty && duration == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                TextField(label, text: $text, prompt: Text("hh:mm:ss"))
                    .textFieldStyle(.roundedBorder)
                    .monospacedDigit()
                    .onSubmit(submit)
                Button(actionTitle, action: submit)
                    .disabled(duration == nil)
            }
            Text(showsError ? errorMessage : " ")
                .font(.caption)
                .foregroundStyle(.red)
                .accessibilityHidden(!showsError)
        }
    }

    private var errorMessage: String {
        minimum > 1
            ? "Enter a time like 00:01:30 (at least \(Int(minimum)) seconds)."
            : "Enter a time like 01:30:00."
    }

    private func submit() {
        guard let duration else { return }
        onSubmit(duration)
        text = ""
    }
}
