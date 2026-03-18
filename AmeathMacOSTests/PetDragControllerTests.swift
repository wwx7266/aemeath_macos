import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class PetDragControllerTests: XCTestCase {
    func test_draggingUpdatesWindowOrigin() {
        let initialOrigin = CGPoint(x: 300, y: 400)
        let translation = CGSize(width: 40, height: 50)

        let updated = PetDragController.updatedOrigin(
            initialOrigin: initialOrigin,
            translation: translation
        )

        XCTAssertEqual(updated, CGPoint(x: 340, y: 450))
    }
}
