import XCTest
@testable import AmeathMacOS

final class PetAnimationSelectorTests: XCTestCase {
    func test_idleStateCyclesThroughIdleVariants() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .idle, isSnapped: false, variantIndex: 0), "idle1")
        XCTAssertEqual(selector.resourceName(for: .idle, isSnapped: false, variantIndex: 1), "idle2")
        XCTAssertEqual(selector.resourceName(for: .idle, isSnapped: false, variantIndex: 3), "idle4")
    }

    func test_restStateUsesScreenVariantsWhenSnapped() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .rest, isSnapped: true, variantIndex: 0), "screen1")
        XCTAssertEqual(selector.resourceName(for: .rest, isSnapped: true, variantIndex: 2), "screen3")
    }

    func test_movingStatesRemainOnMoveAnimation() {
        let selector = PetAnimationSelector()

        XCTAssertEqual(selector.resourceName(for: .wander, isSnapped: false, variantIndex: 0), "move")
        XCTAssertEqual(selector.resourceName(for: .follow, isSnapped: true, variantIndex: 2), "move")
        XCTAssertEqual(selector.resourceName(for: .curious, isSnapped: false, variantIndex: 3), "move")
        XCTAssertEqual(selector.resourceName(for: .drag, isSnapped: false, variantIndex: 1), "drag")
    }
}
