import AppKit

/// The mascot artwork bundled in `Contents/Resources` by `scripts/build-app.sh`.
/// Running outside the app bundle (`swift run`) falls back to SF Symbols.
@MainActor
enum MascotImages {
    static let menuBarAwake = menuBarImage(named: "menubar-awake", fallbackSymbol: "cup.and.saucer.fill")
    static let menuBarEepy = menuBarImage(named: "menubar-eepy", fallbackSymbol: "moon.zzz")
    static let awake = artwork(named: "mascot-awake") ?? NSApp.applicationIconImage ?? NSImage()
    static let eepy = artwork(named: "mascot-eepy") ?? NSApp.applicationIconImage ?? NSImage()

    private static let menuBarSize = NSSize(width: 18, height: 18)

    private static func menuBarImage(named name: String, fallbackSymbol: String) -> NSImage? {
        let image = artwork(named: name) ?? NSImage(systemSymbolName: fallbackSymbol, accessibilityDescription: nil)
        image?.size = menuBarSize
        image?.isTemplate = true
        return image
    }

    private static func artwork(named name: String) -> NSImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "svg") else { return nil }
        return NSImage(contentsOf: url)
    }
}
