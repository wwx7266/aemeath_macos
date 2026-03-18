import AppKit

final class AppCoordinator {
    private let settingsStore: PetSettingsStore
    private let petWindowController: PetWindowController
    private var settingsWindowController: SettingsWindowController?
    private lazy var mainMenuController = MainMenuController(
        onToggleVisibility: { [weak self] in self?.toggleVisibility() },
        onTogglePause: { [weak self] in self?.togglePause() },
        onToggleFollowMouse: { [weak self] in self?.toggleFollowMouse() },
        onToggleClickThrough: { [weak self] in self?.toggleClickThrough() },
        onOpenSettings: { [weak self] in self?.openSettings() },
        onQuit: { [weak self] in self?.quit() }
    )
    private lazy var statusItemController = StatusItemController(
        onToggleVisibility: { [weak self] in self?.toggleVisibility() },
        onTogglePause: { [weak self] in self?.togglePause() },
        onToggleFollowMouse: { [weak self] in self?.toggleFollowMouse() },
        onToggleClickThrough: { [weak self] in self?.toggleClickThrough() },
        onOpenSettings: { [weak self] in self?.openSettings() },
        onQuit: { [weak self] in self?.quit() }
    )

    init(settingsStore: PetSettingsStore = PetSettingsStore(userDefaults: .standard)) {
        self.settingsStore = settingsStore
        self.petWindowController = PetWindowController(settingsStore: settingsStore)
    }

    func start() {
        petWindowController.showPet()
        statusItemController.install()
        mainMenuController.install()
        refreshMenuState()
    }

    private func refreshMenuState() {
        statusItemController.update(
            isVisible: petWindowController.isPetVisible,
            isPaused: petWindowController.isPaused,
            followMouse: petWindowController.followMouseEnabled,
            clickThrough: petWindowController.clickThroughEnabled
        )
        mainMenuController.update(
            isVisible: petWindowController.isPetVisible,
            isPaused: petWindowController.isPaused,
            followMouse: petWindowController.followMouseEnabled,
            clickThrough: petWindowController.clickThroughEnabled
        )
    }

    private func toggleVisibility() {
        if petWindowController.isPetVisible {
            petWindowController.hidePet()
        } else {
            petWindowController.showPet()
        }
        refreshMenuState()
    }

    private func togglePause() {
        petWindowController.setPaused(!petWindowController.isPaused)
        refreshMenuState()
    }

    private func toggleFollowMouse() {
        petWindowController.setFollowMouse(!petWindowController.followMouseEnabled)
        refreshMenuState()
    }

    private func toggleClickThrough() {
        petWindowController.setClickThrough(!petWindowController.clickThroughEnabled)
        refreshMenuState()
    }

    private func openSettings() {
        let controller = SettingsWindowController(settings: petWindowController.currentSettingsSnapshot) { [weak self] settings in
            self?.petWindowController.apply(settings: settings)
            self?.refreshMenuState()
        }
        settingsWindowController = controller
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
    }

    private func quit() {
        NSApp.terminate(nil)
    }
}
