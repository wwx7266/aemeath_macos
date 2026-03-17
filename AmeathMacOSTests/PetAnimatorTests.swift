import XCTest
@testable import AmeathMacOS

final class PetAnimatorTests: XCTestCase {
    func test_loopingAnimationWrapsToFirstFrame() {
        let asset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            frameNames: ["idle-1", "idle-2"]
        )
        let animator = PetAnimator(assets: [.idle: asset])

        animator.play(.idle)
        XCTAssertEqual(animator.currentFrameName, "idle-1")

        animator.tick()
        XCTAssertEqual(animator.currentFrameName, "idle-2")

        animator.tick()
        XCTAssertEqual(animator.currentFrameName, "idle-1")
    }

    func test_nonLoopingAnimationStopsOnLastFrame() {
        let asset = AnimationAsset(
            frameRate: 8,
            loops: false,
            anchorX: 0.5,
            anchorY: 0.5,
            frameNames: ["rest-1", "rest-2"]
        )
        let animator = PetAnimator(assets: [.rest: asset])

        animator.play(.rest)
        animator.tick()
        animator.tick()

        XCTAssertEqual(animator.currentFrameName, "rest-2")
    }
}
