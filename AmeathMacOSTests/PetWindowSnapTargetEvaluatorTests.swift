import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetWindowSnapTargetEvaluatorTests: XCTestCase {
    func test_returnsTopEdgeSnapOriginForVisibleWindow() {
        let evaluator = PetWindowSnapTargetEvaluator()
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let petSize = CGSize(width: 160, height: 160)
        let windowFrame = CGRect(x: 640, y: 360, width: 500, height: 320)

        let origin = evaluator.snapOrigin(
            for: windowFrame,
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertEqual(origin, CGPoint(x: 980, y: 685))
    }

    func test_returnsNilWhenSnapOriginWouldLeaveVisibleFrame() {
        let evaluator = PetWindowSnapTargetEvaluator()
        let visibleFrame = CGRect(x: 0, y: 0, width: 800, height: 600)
        let petSize = CGSize(width: 160, height: 160)
        let windowFrame = CGRect(x: 20, y: 20, width: 120, height: 80)

        let origin = evaluator.snapOrigin(
            for: windowFrame,
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertNil(origin)
    }

    func test_fallsBackInsideWindowWhenTopEdgePlacementWouldExceedVisibleFrame() {
        let evaluator = PetWindowSnapTargetEvaluator()
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let petSize = CGSize(width: 160, height: 160)
        let windowFrame = CGRect(x: 640, y: 700, width: 500, height: 180)

        let origin = evaluator.snapOrigin(
            for: windowFrame,
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertEqual(origin, CGPoint(x: 980, y: 735))
    }
}
