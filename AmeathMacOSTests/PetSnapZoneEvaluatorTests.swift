import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetSnapZoneEvaluatorTests: XCTestCase {
    func test_originNearTopRightCornerIsSnapped() {
        let evaluator = PetSnapZoneEvaluator()
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let petSize = CGSize(width: 160, height: 160)

        let snapped = evaluator.isSnapped(
            origin: CGPoint(x: 1440 - 160 - 8, y: 900 - 160 - 8),
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertEqual(snapped, true)
    }

    func test_originAwayFromTopRightCornerIsNotSnapped() {
        let evaluator = PetSnapZoneEvaluator()
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let petSize = CGSize(width: 160, height: 160)

        let snapped = evaluator.isSnapped(
            origin: CGPoint(x: 400, y: 300),
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertEqual(snapped, false)
    }
}
