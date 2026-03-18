import CoreGraphics
import XCTest
@testable import AmeathMacOS

final class FrontmostWindowFrameProviderTests: XCTestCase {
    func test_windowFramePrefersFirstLayerZeroWindowForTargetPID() {
        let provider = FrontmostWindowFrameProvider()
        let windows: [[String: Any]] = [
            [
                kCGWindowOwnerPID as String: pid_t(42),
                kCGWindowLayer as String: 1,
                kCGWindowBounds as String: CGRect(x: 10, y: 10, width: 50, height: 50).dictionaryRepresentation as Any
            ],
            [
                kCGWindowOwnerPID as String: pid_t(42),
                kCGWindowLayer as String: 0,
                kCGWindowBounds as String: CGRect(x: 100, y: 200, width: 800, height: 600).dictionaryRepresentation as Any
            ],
            [
                kCGWindowOwnerPID as String: pid_t(42),
                kCGWindowLayer as String: 0,
                kCGWindowBounds as String: CGRect(x: 300, y: 400, width: 700, height: 500).dictionaryRepresentation as Any
            ]
        ]

        let frame = provider.windowFrame(from: windows, targetPID: 42)

        XCTAssertEqual(frame, CGRect(x: 100, y: 200, width: 800, height: 600))
    }

    func test_windowFrameIgnoresOtherProcessesAndInvalidBounds() {
        let provider = FrontmostWindowFrameProvider()
        let windows: [[String: Any]] = [
            [
                kCGWindowOwnerPID as String: pid_t(7),
                kCGWindowLayer as String: 0,
                kCGWindowBounds as String: CGRect(x: 5, y: 5, width: 100, height: 100).dictionaryRepresentation as Any
            ],
            [
                kCGWindowOwnerPID as String: pid_t(42),
                kCGWindowLayer as String: 0,
                kCGWindowBounds as String: CGRect(x: 0, y: 0, width: 0, height: 100).dictionaryRepresentation as Any
            ]
        ]

        let frame = provider.windowFrame(from: windows, targetPID: 42)

        XCTAssertNil(frame)
    }
}
