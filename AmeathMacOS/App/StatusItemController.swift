import AppKit

final class StatusItemController: NSObject {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let onToggleVisibility: () -> Void
    private let onTogglePause: () -> Void
    private let onToggleFollowMouse: () -> Void
    private let onToggleClickThrough: () -> Void
    private let onOpenSettings: () -> Void
    private let onQuit: () -> Void

    private var isVisible = true
    private var isPaused = false
    private var followMouse = false
    private var clickThrough = false

    init(
        onToggleVisibility: @escaping () -> Void,
        onTogglePause: @escaping () -> Void,
        onToggleFollowMouse: @escaping () -> Void,
        onToggleClickThrough: @escaping () -> Void,
        onOpenSettings: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.onToggleVisibility = onToggleVisibility
        self.onTogglePause = onTogglePause
        self.onToggleFollowMouse = onToggleFollowMouse
        self.onToggleClickThrough = onToggleClickThrough
        self.onOpenSettings = onOpenSettings
        self.onQuit = onQuit
    }

    func install() {
        if let button = statusItem.button {
            button.title = "Ameath"
        }
        rebuildMenu()
    }

    func update(isVisible: Bool, isPaused: Bool, followMouse: Bool, clickThrough: Bool) {
        self.isVisible = isVisible
        self.isPaused = isPaused
        self.followMouse = followMouse
        self.clickThrough = clickThrough
        rebuildMenu()
    }

    private func rebuildMenu() {
        statusItem.menu = PetControlMenuBuilder.buildMenu(
            isVisible: isVisible,
            isPaused: isPaused,
            followMouse: followMouse,
            clickThrough: clickThrough,
            target: self,
            actionMap: .statusBar
        )
    }

    @objc
    func toggleVisibility() {
        onToggleVisibility()
    }

    @objc
    func togglePause() {
        onTogglePause()
    }

    @objc
    func toggleFollowMouse() {
        onToggleFollowMouse()
    }

    @objc
    func toggleClickThrough() {
        onToggleClickThrough()
    }

    @objc
    func openSettings() {
        onOpenSettings()
    }

    @objc
    func quit() {
        onQuit()
    }
}
