import AppKit
import XCTest
@testable import AmeathMacOS

final class PetAnimatorTests: XCTestCase {
    func test_loopingAnimationWrapsToFirstFrame() {
        let asset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let animator = PetAnimator(
            assets: [.idle: asset],
            frames: [.idle: [
                NSImage(size: NSSize(width: 16, height: 16)),
                NSImage(size: NSSize(width: 24, height: 24))
            ]]
        )

        animator.play(.idle)
        XCTAssertEqual(animator.currentFrameImage?.size.width, 16)

        animator.tick()
        XCTAssertEqual(animator.currentFrameImage?.size.width, 24)

        animator.tick()
        XCTAssertEqual(animator.currentFrameImage?.size.width, 16)
    }

    func test_nonLoopingAnimationStopsOnLastFrame() {
        let asset = AnimationAsset(
            frameRate: 8,
            loops: false,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle2"
        )
        let animator = PetAnimator(
            assets: [.rest: asset],
            frames: [.rest: [
                NSImage(size: NSSize(width: 12, height: 12)),
                NSImage(size: NSSize(width: 20, height: 20))
            ]]
        )

        animator.play(.rest)
        animator.tick()
        animator.tick()

        XCTAssertEqual(animator.currentFrameImage?.size.width, 20)
    }

    func test_playUsesProvidedFrameInterval() {
        let asset = AnimationAsset(
            frameRate: 12,
            loops: true,
            anchorX: 0.5,
            anchorY: 0.5,
            resourceName: "idle1"
        )
        let animator = PetAnimator(
            assets: [.idle: asset],
            frames: [.idle: [NSImage(size: NSSize(width: 16, height: 16))]],
            frameIntervals: [.idle: 0.2]
        )

        animator.play(.idle)

        XCTAssertEqual(animator.currentFrameInterval, 0.2)
    }
}
