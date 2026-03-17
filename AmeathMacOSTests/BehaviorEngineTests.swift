import XCTest
@testable import AmeathMacOS

final class BehaviorEngineTests: XCTestCase {
    func test_farPointerTransitionsToFollow() {
        let engine = BehaviorEngine(config: .test)

        let state = engine.nextState(
            current: .idle,
            pointerDistance: 240,
            elapsedIdle: 2,
            randomValue: 0.1
        )

        XCTAssertEqual(state, .follow)
    }

    func test_idleMayTransitionToRestWhenUndisturbed() {
        let engine = BehaviorEngine(config: .test)

        let state = engine.nextState(
            current: .idle,
            pointerDistance: 999,
            elapsedIdle: 30,
            randomValue: 0.95
        )

        XCTAssertEqual(state, .rest)
    }
}
