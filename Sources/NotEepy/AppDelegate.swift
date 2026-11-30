import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var model: AppModel?
    private var statusItemController: StatusItemController?
    private let updater = Updater()

    func applicationDidFinishLaunching(_ notification: Notification) {
        let model = AppModel(store: SettingsStore())
        statusItemController = StatusItemController(model: model, updater: updater)
        self.model = model
        model.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        model?.shutDown()
    }
}
