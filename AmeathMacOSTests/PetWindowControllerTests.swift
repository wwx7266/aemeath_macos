import XCTest
@testable import AmeathMacOS

final class PetWindowControllerTests: XCTestCase {
    func test_windowCanBecomeKeyForInteraction() {
        let controller = PetWindowController()

        XCTAssertEqual(controller.window?.canBecomeKey, true)
    }
}
