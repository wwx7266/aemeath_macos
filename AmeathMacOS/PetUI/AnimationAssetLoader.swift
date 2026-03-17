import Foundation

struct AnimationAssetLoader {
    let bundle: Bundle
    let basePath: String

    init(bundle: Bundle = .main, basePath: String = "Animations") {
        self.bundle = bundle
        self.basePath = basePath
    }

    func loadAsset(for action: BehaviorState) throws -> AnimationAsset {
        guard let url = bundle.url(
            forResource: "metadata",
            withExtension: "json",
            subdirectory: "\(basePath)/\(action.resourceDirectoryName)"
        ) else {
            throw AnimationAssetLoaderError.missingMetadata(action.resourceDirectoryName)
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(AnimationAsset.self, from: data)
    }
}

enum AnimationAssetLoaderError: Error, Equatable {
    case missingMetadata(String)
}
