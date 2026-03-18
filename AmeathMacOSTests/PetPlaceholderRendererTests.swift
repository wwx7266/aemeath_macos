import AppKit
import XCTest
@testable import AmeathMacOS

final class PetPlaceholderRendererTests: XCTestCase {
    func test_rendererProducesImageForFrameName() {
        let image = PetPlaceholderRenderer.image(
            frameName: "idle-placeholder-1",
            size: NSSize(width: 160, height: 160)
        )

        XCTAssertEqual(image.size, NSSize(width: 160, height: 160))
    }
}
