import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetDragControllerTests: XCTestCase {
    func test_draggingUpdatesWindowOrigin() {
        let initialOrigin = CGPoint(x: 300, y: 400)
        let dragStartLocation = CGPoint(x: 600, y: 500)
        let currentMouseLocation = CGPoint(x: 640, y: 550)

        let updated = PetDragController.updatedOrigin(
            initialOrigin: initialOrigin,
            dragStartLocation: dragStartLocation,
            currentMouseLocation: currentMouseLocation
        )

        XCTAssertEqual(updated, CGPoint(x: 340, y: 450))
    }
}
