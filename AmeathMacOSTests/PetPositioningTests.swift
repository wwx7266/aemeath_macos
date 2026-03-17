import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetPositioningTests: XCTestCase {
    func test_clampsPetIntoVisibleFrame() {
        let visibleFrame = CGRect(x: 0, y: 0, width: 1440, height: 900)
        let petSize = CGSize(width: 160, height: 160)
        let proposed = CGPoint(x: 1500, y: -40)

        let clamped = PetPositioning.clamp(
            proposed,
            petSize: petSize,
            visibleFrame: visibleFrame
        )

        XCTAssertEqual(clamped, CGPoint(x: 1280, y: 0))
    }
}
