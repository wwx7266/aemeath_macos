import AppKit

final class PetAnimator {
    private let assets: [BehaviorState: AnimationAsset]
    private let frames: [BehaviorState: [NSImage]]
    private let frameIntervals: [BehaviorState: TimeInterval]
    private let namedAssets: [String: AnimationAsset]
    private let namedFrames: [String: [NSImage]]
    private let namedFrameIntervals: [String: TimeInterval]
    private var currentAsset: AnimationAsset?
    private var currentFrames: [NSImage] = []
    private var currentFrameIndex = 0

    private(set) var currentFrameImage: NSImage?
    private(set) var currentFrameName = ""
    private(set) var currentFrameInterval: TimeInterval = 1.0 / 12.0

    init(
        assets: [BehaviorState: AnimationAsset] = [:],
        frames: [BehaviorState: [NSImage]] = [:],
        frameIntervals: [BehaviorState: TimeInterval] = [:],
        namedAssets: [String: AnimationAsset] = [:],
        namedFrames: [String: [NSImage]] = [:],
        namedFrameIntervals: [String: TimeInterval] = [:]
    ) {
        self.assets = assets
        self.frames = frames
        self.frameIntervals = frameIntervals
        self.namedAssets = namedAssets
        self.namedFrames = namedFrames
        self.namedFrameIntervals = namedFrameIntervals
    }

    func play(_ action: BehaviorState) {
        guard let asset = assets[action], let actionFrames = frames[action], let firstFrame = actionFrames.first else {
            currentAsset = nil
            currentFrames = []
            currentFrameIndex = 0
            currentFrameImage = nil
            currentFrameName = ""
            return
        }

        play(asset: asset, frames: actionFrames, firstFrame: firstFrame, frameInterval: frameIntervals[action] ?? (1.0 / max(asset.frameRate, 1.0)))
    }

    @discardableResult
    func playResource(named resourceName: String) -> Bool {
        guard
            let asset = namedAssets[resourceName],
            let resourceFrames = namedFrames[resourceName],
            let firstFrame = resourceFrames.first
        else {
            return false
        }

        play(
            asset: asset,
            frames: resourceFrames,
            firstFrame: firstFrame,
            frameInterval: namedFrameIntervals[resourceName] ?? (1.0 / max(asset.frameRate, 1.0))
        )
        return true
    }

    private func play(asset: AnimationAsset, frames: [NSImage], firstFrame: NSImage, frameInterval: TimeInterval) {
        currentAsset = asset
        currentFrames = frames
        currentFrameIndex = 0
        currentFrameImage = firstFrame
        currentFrameName = asset.resourceName
        currentFrameInterval = frameInterval
    }

    func tick() {
        guard let asset = currentAsset, !currentFrames.isEmpty else {
            return
        }

        let nextIndex = currentFrameIndex + 1
        if nextIndex < currentFrames.count {
            currentFrameIndex = nextIndex
        } else if asset.loops {
            currentFrameIndex = 0
        } else {
            currentFrameIndex = currentFrames.count - 1
        }

        currentFrameImage = currentFrames[currentFrameIndex]
        currentFrameName = asset.resourceName
    }
}
