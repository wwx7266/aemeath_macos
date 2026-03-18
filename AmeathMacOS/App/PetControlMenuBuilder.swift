import AppKit

enum PetControlActionMap {
    case statusBar
    case mainMenu

    var toggleVisibility: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.toggleVisibility)
        case .mainMenu: #selector(MainMenuController.toggleVisibility)
        }
    }

    var togglePause: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.togglePause)
        case .mainMenu: #selector(MainMenuController.togglePause)
        }
    }

    var toggleFollowMouse: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.toggleFollowMouse)
        case .mainMenu: #selector(MainMenuController.toggleFollowMouse)
        }
    }

    var toggleClickThrough: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.toggleClickThrough)
        case .mainMenu: #selector(MainMenuController.toggleClickThrough)
        }
    }

    var openSettings: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.openSettings)
        case .mainMenu: #selector(MainMenuController.openSettings)
        }
    }

    var quit: Selector {
        switch self {
        case .statusBar: #selector(StatusItemController.quit)
        case .mainMenu: #selector(MainMenuController.quit)
        }
    }
}

enum PetControlMenuBuilder {
    static func buildMenu(
        isVisible: Bool,
        isPaused: Bool,
        followMouse: Bool,
        clickThrough: Bool,
        target: AnyObject?,
        actionMap: PetControlActionMap
    ) -> NSMenu {
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: isVisible ? "隐藏" : "显示", action: actionMap.toggleVisibility, keyEquivalent: ""))
        menu.addItem(NSMenuItem(title: isPaused ? "继续" : "暂停", action: actionMap.togglePause, keyEquivalent: ""))

        let followItem = NSMenuItem(title: "跟随鼠标", action: actionMap.toggleFollowMouse, keyEquivalent: "")
        followItem.state = followMouse ? .on : .off
        menu.addItem(followItem)

        let clickThroughItem = NSMenuItem(title: "鼠标穿透", action: actionMap.toggleClickThrough, keyEquivalent: "")
        clickThroughItem.state = clickThrough ? .on : .off
        menu.addItem(clickThroughItem)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "设置", action: actionMap.openSettings, keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "退出", action: actionMap.quit, keyEquivalent: "q"))
        menu.items.forEach { $0.target = target }
        return menu
    }

    static func buildMainMenu(
        isVisible: Bool,
        isPaused: Bool,
        followMouse: Bool,
        clickThrough: Bool,
        target: AnyObject?,
        actionMap: PetControlActionMap
    ) -> NSMenu {
        let mainMenu = NSMenu(title: "MainMenu")

        let appMenuItem = NSMenuItem(title: "AmeathMacOS", action: nil, keyEquivalent: "")
        let appMenu = NSMenu(title: "AmeathMacOS")
        appMenu.addItem(NSMenuItem(title: "AmeathMacOS", action: nil, keyEquivalent: ""))
        appMenu.addItem(.separator())
        appMenu.addItem(NSMenuItem(title: "隐藏 AmeathMacOS", action: #selector(NSApplication.hide(_:)), keyEquivalent: "h"))
        appMenu.addItem(NSMenuItem(title: "退出 AmeathMacOS", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        let petMenuItem = NSMenuItem(title: "Ameath", action: nil, keyEquivalent: "")
        let petMenu = buildMenu(
            isVisible: isVisible,
            isPaused: isPaused,
            followMouse: followMouse,
            clickThrough: clickThrough,
            target: target,
            actionMap: actionMap
        )
        petMenu.title = "Ameath"
        petMenuItem.submenu = petMenu
        mainMenu.addItem(petMenuItem)

        return mainMenu
    }
}
