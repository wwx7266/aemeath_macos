import XCTest
@testable import AmeathMacOS

final class PetAnimationSelectorTests: XCTestCase {
    func test_idleStateCyclesThroughIdleVariants() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .idle, isPaused: false, isSnapped: false, usesVariantPool: true, variantIndex: 0), "idle1")
        XCTAssertEqual(selector.resourceName(for: .idle, isPaused: false, isSnapped: false, usesVariantPool: true, variantIndex: 1), "idle2")
        XCTAssertEqual(selector.resourceName(for: .idle, isPaused: false, isSnapped: false, usesVariantPool: true, variantIndex: 3), "idle4")
    }

    func test_pausedBaseUsesIdle2WhenNotSnapped() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .rest, isPaused: true, isSnapped: false, usesVariantPool: false, variantIndex: 0), "idle2")
    }

    func test_pausedBaseUsesScreen1WhenSnapped() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .rest, isPaused: true, isSnapped: true, usesVariantPool: false, variantIndex: 0), "screen1")
    }

    func test_pausedVariantPoolUsesScreenVariantsWhenSnapped() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .rest, isPaused: true, isSnapped: true, usesVariantPool: true, variantIndex: 0), "screen1")
        XCTAssertEqual(selector.resourceName(for: .rest, isPaused: true, isSnapped: true, usesVariantPool: true, variantIndex: 2), "screen3")
    }

    func test_movingStatesRemainOnMoveAnimation() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .wander, isPaused: false, isSnapped: false, usesVariantPool: false, variantIndex: 0), "move")
        XCTAssertEqual(selector.resourceName(for: .follow, isPaused: false, isSnapped: true, usesVariantPool: true, variantIndex: 2), "move")
        XCTAssertEqual(selector.resourceName(for: .curious, isPaused: false, isSnapped: false, usesVariantPool: true, variantIndex: 3), "move")
        XCTAssertEqual(selector.resourceName(for: .drag, isPaused: false, isSnapped: false, usesVariantPool: false, variantIndex: 1), "drag")
    }
}
