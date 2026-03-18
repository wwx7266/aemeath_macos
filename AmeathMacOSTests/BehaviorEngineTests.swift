import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class BehaviorEngineTests: XCTestCase {
    func test_farPointerTransitionsToFollow() {
        let engine = BehaviorEngine(config: .test)

        let snapshot = engine.nextSnapshot(
            current: .idle,
            petOrigin: CGPoint(x: 200, y: 200),
            pointerLocation: CGPoint(x: 520, y: 520),
            elapsedIdle: 2,
            randomValue: 0.1
        )

        XCTAssertEqual(snapshot.state, .follow)
    }

    func test_nearPointerTransitionsToCurious() {
        let engine = BehaviorEngine(config: .test)

        let snapshot = engine.nextSnapshot(
            current: .wander,
            petOrigin: CGPoint(x: 200, y: 200),
            pointerLocation: CGPoint(x: 250, y: 245),
            elapsedIdle: 1,
            randomValue: 0.2
        )

        XCTAssertEqual(snapshot.state, .curious)
    }

    func test_idleMayTransitionToRestWhenUndisturbed() {
        let engine = BehaviorEngine(config: .test)

        let snapshot = engine.nextSnapshot(
            current: .idle,
            petOrigin: CGPoint(x: 200, y: 200),
            pointerLocation: CGPoint(x: 230, y: 230),
            elapsedIdle: 30,
            randomValue: 0.95
        )

        XCTAssertEqual(snapshot.state, .rest)
    }

    func test_restTransitionsBackToWanderWhenPointerIsFar() {
        let engine = BehaviorEngine(config: .test)

        let snapshot = engine.nextSnapshot(
            current: .rest,
            petOrigin: CGPoint(x: 100, y: 100),
            pointerLocation: CGPoint(x: 450, y: 450),
            elapsedIdle: 0,
            randomValue: 0.1
        )

        XCTAssertEqual(snapshot.state, .follow)
    }

    func test_snapshotProducesMovementTargetForFollow() {
        let engine = BehaviorEngine(config: .test)

        let snapshot = engine.nextSnapshot(
            current: .follow,
            petOrigin: CGPoint(x: 100, y: 100),
            pointerLocation: CGPoint(x: 400, y: 420),
            elapsedIdle: 0,
            randomValue: 0.5
        )

        XCTAssertNotNil(snapshot.target)
    }
}
