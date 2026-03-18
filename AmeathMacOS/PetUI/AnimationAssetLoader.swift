import Foundation

struct AnimationAssetLoader {
    let bundle: Bundle
    let basePaths: [String]

    init(bundle: Bundle = .main, basePaths: [String] = ["Animations", "Resources/Animations"]) {
        self.bundle = bundle
        self.basePaths = basePaths
    }

    func loadAsset(for action: BehaviorState) throws -> AnimationAsset {
        let url = basePaths.compactMap { basePath in
            bundle.url(
                forResource: "metadata",
                withExtension: "json",
                subdirectory: "\(basePath)/\(action.resourceDirectoryName)"
            )
        }.first

        guard let url else {
            throw AnimationAssetLoaderError.missingMetadata(action.resourceDirectoryName)
        }

        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(AnimationAsset.self, from: data)
    }
}

enum AnimationAssetLoaderError: Error, Equatable {
    case missingMetadata(String)
}
