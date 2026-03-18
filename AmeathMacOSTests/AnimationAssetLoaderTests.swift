import XCTest
@testable import AmeathMacOS

final class AnimationAssetLoaderTests: XCTestCase {
    func test_mainBundleLoadsIdleMetadata() throws {
        let loader = AnimationAssetLoader(bundle: .main)

        let asset = try loader.loadAsset(for: .idle)

        XCTAssertEqual(asset.resourceName, "idle1")
        XCTAssertTrue(asset.loops)
    }
}
