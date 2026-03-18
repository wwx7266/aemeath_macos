import XCTest
@testable import AmeathMacOS

final class AccessibilityWindowFrameResolverTests: XCTestCase {
    func test_resolveFrameReturnsRectFromPositionAndSizeValues() {
        let resolver = AccessibilityWindowFrameResolver()
        let frame = resolver.resolveFrame(
            positionValue: AXValueCreate(.cgPoint, &Self.position),
            sizeValue: AXValueCreate(.cgSize, &Self.size)
        )

        XCTAssertEqual(frame, CGRect(x: 120, y: 240, width: 800, height: 600))
    }

    func test_resolveFrameReturnsNilForInvalidValues() {
        let resolver = AccessibilityWindowFrameResolver()

        XCTAssertNil(resolver.resolveFrame(positionValue: nil, sizeValue: nil))
    }

    private static var position = CGPoint(x: 120, y: 240)
    private static var size = CGSize(width: 800, height: 600)
}
