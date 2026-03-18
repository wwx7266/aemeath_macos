import XCTest
@testable import AmeathMacOS

final class PetWindowControllerTests: XCTestCase {
    func test_windowCanBecomeKeyForInteraction() {
        let controller = PetWindowController()

        XCTAssertEqual(controller.window?.canBecomeKey, true)
    }

    func test_draggingSwitchesAnimatorToDragResource() {
        let dragAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "drag"
        )
        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .wander: idleAsset, .follow: idleAsset, .rest: idleAsset, .drag: dragAsset],
            frames: [
                .idle: [Self.emptyImage()],
                .wander: [Self.emptyImage()],
                .follow: [Self.emptyImage()],
                .rest: [Self.emptyImage()],
                .drag: [Self.emptyImage()]
            ]
        )
        let controller = PetWindowController(animator: animator)

        controller.beginDragForTesting(at: .zero)

        XCTAssertEqual(animator.currentFrameName, "drag")
    }

    func test_setClickThroughUpdatesWindowMouseHandling() {
        let controller = PetWindowController()

        controller.setClickThrough(true)

        XCTAssertEqual(controller.window?.ignoresMouseEvents, true)
    }

    func test_setDisplayPriorityUpdatesWindowLevel() {
        let controller = PetWindowController()

        controller.setDisplayPriority(.desktop)

        XCTAssertEqual(controller.window?.level, .normal)
    }

    func test_hidePetOrdersWindowOut() {
        let controller = PetWindowController()

        controller.showPet()
        controller.hidePet()

        XCTAssertEqual(controller.window?.isVisible, false)
    }

    func test_applySettingsPersistsUpdatedFlagsWithoutLosingPosition() throws {
        let suiteName = "PetWindowControllerTests.applySettings"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        let store = PetSettingsStore(userDefaults: userDefaults)
        var seeded = PetSettings.defaults
        seeded.lastKnownX = 512
        seeded.lastKnownY = 256
        try store.save(seeded)

        let controller = PetWindowController(settingsStore: store)
        var updated = seeded
        updated.followMouse = true
        updated.clickThrough = true

        controller.apply(settings: updated)

        let loaded = try store.load()
        XCTAssertEqual(loaded.followMouse, true)
        XCTAssertEqual(loaded.clickThrough, true)
        XCTAssertEqual(loaded.lastKnownX, 512)
        XCTAssertEqual(loaded.lastKnownY, 256)
    }

    private static func emptyImage() -> NSImage {
        NSImage(size: NSSize(width: 16, height: 16))
    }
}
