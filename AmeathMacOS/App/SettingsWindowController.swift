import AppKit

final class SettingsWindowController: NSWindowController {
    init(settings: PetSettings, onSave: @escaping (PetSettings) -> Void) {
        let viewController = SettingsViewController(settings: settings, onSave: onSave)
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 220),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Ameath 设置"
        window.contentViewController = viewController
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
}
