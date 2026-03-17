import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetDragControllerTests: XCTestCase {
    func test_draggingUpdatesWindowOrigin() {
        let initialOrigin = CGPoint(x: 300, y: 400)
        let dragStart = CGPoint(x: 50, y: 60)
        let currentPoint = CGPoint(x: 90, y: 110)

        let updated = PetDragController.updatedOrigin(
            initialOrigin: initialOrigin,
            dragStart: dragStart,
            currentPoint: currentPoint
        )

        XCTAssertEqual(updated, CGPoint(x: 340, y: 450))
    }
}
