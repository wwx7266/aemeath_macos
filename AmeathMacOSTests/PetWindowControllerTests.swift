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

    private static func emptyImage() -> NSImage {
        NSImage(size: NSSize(width: 16, height: 16))
    }
}
