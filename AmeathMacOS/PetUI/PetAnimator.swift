import Foundation

final class PetAnimator {
    private let assets: [BehaviorState: AnimationAsset]
    private var currentAsset: AnimationAsset?
    private var currentFrameIndex = 0

    private(set) var currentFrameName = ""

    init(assets: [BehaviorState: AnimationAsset] = [:]) {
        self.assets = assets
    }

    func play(_ action: BehaviorState) {
        guard let asset = assets[action], let firstFrame = asset.frameNames.first else {
            currentAsset = nil
            currentFrameIndex = 0
            currentFrameName = ""
            return
        }

        currentAsset = asset
        currentFrameIndex = 0
        currentFrameName = firstFrame
    }

    func tick() {
        guard let asset = currentAsset, !asset.frameNames.isEmpty else {
            return
        }

        let nextIndex = currentFrameIndex + 1
        if nextIndex < asset.frameNames.count {
            currentFrameIndex = nextIndex
        } else if asset.loops {
            currentFrameIndex = 0
        } else {
            currentFrameIndex = asset.frameNames.count - 1
        }

        currentFrameName = asset.frameNames[currentFrameIndex]
    }
}
