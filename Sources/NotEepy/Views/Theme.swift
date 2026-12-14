import AppKit
import SwiftUI

/// Colors taken from the mascot, tuned for WCAG AA contrast in light and dark mode.
enum Theme {
    static let accent = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor(red: 1.0, green: 0.62, blue: 0.79, alpha: 1)    // #FF9ECA
            : NSColor(red: 0.69, green: 0.18, blue: 0.40, alpha: 1)  // #B02E66
    })

    /// Text drawn on top of `accent`.
    static let onAccent = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? .black : .white
    })

    static let midnight = Color(red: 0.13, green: 0.11, blue: 0.26)
    static let plum = Color(red: 0.31, green: 0.18, blue: 0.36)

    static let popoverWidth: CGFloat = 340
}

/// A switch pinned to the trailing edge, so stacked settings line up.
struct TrailingSwitchToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .top) {
            configuration.label
            Spacer(minLength: 12)
            Toggle("", isOn: configuration.$isOn)
                .labelsHidden()
                .toggleStyle(.switch)
        }
    }
}
