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
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: isVisible ? "隐藏" : "显示", action: #selector(toggleVisibility), keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: isPaused ? "继续" : "暂停", action: #selector(togglePause), keyEquivalent: ""))

        let followItem = NSMenuItem(title: "跟随鼠标", action: #selector(toggleFollowMouse), keyEquivalent: "")
        followItem.state = followMouse ? .on : .off
        menu.addItem(followItem)

        let clickThroughItem = NSMenuItem(title: "鼠标穿透", action: #selector(toggleClickThrough), keyEquivalent: "")
        clickThroughItem.state = clickThrough ? .on : .off
        menu.addItem(clickThroughItem)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "设置", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "退出", action: #selector(quit), keyEquivalent: "q"))
        menu.items.forEach { $0.target = self }
        statusItem.menu = menu
    }

    @objc
    private func toggleVisibility() {
        onToggleVisibility()
    }

    @objc
    private func togglePause() {
        onTogglePause()
    }

    @objc
    private func toggleFollowMouse() {
        onToggleFollowMouse()
    }

    @objc
    private func toggleClickThrough() {
        onToggleClickThrough()
    }

    @objc
    private func openSettings() {
        onOpenSettings()
    }

    @objc
    private func quit() {
        onQuit()
    }
}
