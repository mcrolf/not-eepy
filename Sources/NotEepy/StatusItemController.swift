import AppKit
import SwiftUI
import NotEepyCore

/// The menu bar item: mascot icon, optional countdown, and the popover.
@MainActor
final class StatusItemController: NSObject {
    private let model: AppModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private var eventMonitor: Any?

    init(model: AppModel, updater: Updater) {
        self.model = model
        super.init()
        configurePopover(updater: updater)
        configureButton()
        model.onSync = { [weak self] in self?.refresh() }
        refresh()
    }

    private func configurePopover(updater: Updater) {
        let hosting = NSHostingController(rootView: MenuView(model: model, updater: updater))
        hosting.sizingOptions = .preferredContentSize
        popover.contentViewController = hosting
        popover.behavior = .transient
        popover.animates = true
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        button.target = self
        button.action = #selector(togglePopover)
        button.imagePosition = .imageLeading
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            NSApp.activate()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    private func refresh() {
        guard let button = statusItem.button else { return }
        button.image = model.isAwake ? MascotImages.menuBarAwake : MascotImages.menuBarEepy
        button.attributedTitle = NSAttributedString(string: countdownTitle, attributes: [
            .font: NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize, weight: .regular),
        ])
        button.setAccessibilityLabel(StatusText.accessibilitySummary(for: model))
    }

    private var countdownTitle: String {
        guard model.settings.showsCountdownInMenuBar, let remaining = model.remaining else { return "" }
        return " " + DurationText.countdown(remaining)
    }
}
