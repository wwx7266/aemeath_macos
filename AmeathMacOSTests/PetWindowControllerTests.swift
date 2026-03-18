import XCTest
@testable import AmeathMacOS

final class PetWindowControllerTests: XCTestCase {
    private final class StubForegroundWindowProvider: ForegroundWindowFrameProviding {
        var frame: CGRect?

        func frontmostWindowFrame() -> CGRect? {
            frame
        }
    }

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

    func test_followMouseBehaviorSwitchesAnimatorToFollowResource() throws {
        let suiteName = "PetWindowControllerTests.followMouse"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.followMouse = true
        try PetSettingsStore(userDefaults: userDefaults).save(settings)

        let moveAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "move"
        )
        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .wander: moveAsset, .follow: moveAsset, .curious: moveAsset, .rest: idleAsset, .drag: moveAsset],
            frames: [
                .idle: [Self.emptyImage()],
                .wander: [Self.emptyImage()],
                .follow: [Self.emptyImage()],
                .curious: [Self.emptyImage()],
                .rest: [Self.emptyImage()],
                .drag: [Self.emptyImage()]
            ]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator
        )

        controller.updateBehaviorForTesting(pointerLocation: CGPoint(x: 520, y: 520))

        XCTAssertEqual(animator.currentFrameName, "move")
    }

    func test_pausedSnappedPetUsesScreenAnimationVariant() throws {
        let suiteName = "PetWindowControllerTests.screenSnap"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let screenAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "screen1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: idleAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()]],
            namedAssets: ["screen1": screenAsset],
            namedFrames: ["screen1": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.setPaused(true)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(animator.currentFrameName, "screen1")
        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 980, y: 685))
    }

    func test_pausedUnsnappedPetUsesIdle2BaseFrame() throws {
        let suiteName = "PetWindowControllerTests.pausedBase"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = nil

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let pausedAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle2"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: pausedAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()]],
            namedAssets: ["idle2": pausedAsset],
            namedFrames: ["idle2": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.setPaused(true)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(animator.currentFrameName, "idle2")
        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 320, y: 180))
    }

    func test_enabledScreenSnapDoesNotSnapWithoutPause() throws {
        let suiteName = "PetWindowControllerTests.screenSnapWithoutPause"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let screenAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "screen1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: idleAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()]],
            namedAssets: ["screen1": screenAsset],
            namedFrames: ["screen1": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(animator.currentFrameName, "idle1")
        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 320, y: 180))
    }

    func test_losingForegroundSnapRestoresPreviousOrigin() throws {
        let suiteName = "PetWindowControllerTests.screenSnapRestore"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let screenAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "screen1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: idleAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()]],
            namedAssets: ["screen1": screenAsset],
            namedFrames: ["screen1": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.setPaused(true)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        provider.frame = nil
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 320, y: 180))
    }

    func test_pausedSnapTracksMovingForegroundWindow() throws {
        let suiteName = "PetWindowControllerTests.screenSnapTrackMovement"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let screenAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "screen1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: idleAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()]],
            namedAssets: ["screen1": screenAsset],
            namedFrames: ["screen1": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.setPaused(true)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)
        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 980, y: 685))

        provider.frame = CGRect(x: 700, y: 320, width: 480, height: 280)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 1020, y: 605))
    }

    func test_interactionKeepsSnappedOriginWhenForegroundWindowTemporarilyUnavailable() throws {
        let suiteName = "PetWindowControllerTests.screenSnapInteraction"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        var settings = PetSettings.defaults
        settings.screenSnapEnabled = true
        settings.lastKnownX = 320
        settings.lastKnownY = 180
        try PetSettingsStore(userDefaults: userDefaults).save(settings)
        let provider = StubForegroundWindowProvider()
        provider.frame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let idleAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let screenAsset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "screen1"
        )
        let animator = PetAnimator(
            assets: [.idle: idleAsset, .rest: idleAsset, .drag: idleAsset],
            frames: [.idle: [Self.emptyImage()], .rest: [Self.emptyImage()], .drag: [Self.emptyImage()]],
            namedAssets: ["screen1": screenAsset],
            namedFrames: ["screen1": [Self.emptyImage()]]
        )
        let controller = PetWindowController(
            settingsStore: PetSettingsStore(userDefaults: userDefaults),
            animator: animator,
            foregroundWindowProvider: provider
        )

        controller.showPet()
        controller.setPaused(true)
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)
        controller.beginInteractionForTesting()

        provider.frame = nil
        controller.syncPresentationForTesting(visibleFrame: CGRect(x: 0, y: 0, width: 1440, height: 900), variantIndex: 0)

        XCTAssertEqual(controller.window?.frame.origin, CGPoint(x: 980, y: 685))
    }

    private static func emptyImage() -> NSImage {
        NSImage(size: NSSize(width: 16, height: 16))
    }
}
