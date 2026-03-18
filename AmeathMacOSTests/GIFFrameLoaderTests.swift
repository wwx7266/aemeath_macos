import AppKit
import XCTest
@testable import AmeathMacOS

final class GIFFrameLoaderTests: XCTestCase {
    func test_mainBundleDecodesMultipleFramesFromIdleGIF() throws {
        let loader = GIFFrameLoader(bundle: .main)

        let frames = try loader.loadFrames(named: "idle1")

        XCTAssertGreaterThan(frames.count, 1)
        XCTAssertEqual(frames.first?.size.width, 200)
    }
}
