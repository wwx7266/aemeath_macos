import AppKit

final class PetAnimator {
    private let assets: [BehaviorState: AnimationAsset]
    private let frames: [BehaviorState: [NSImage]]
    private let frameIntervals: [BehaviorState: TimeInterval]
    private var currentAsset: AnimationAsset?
    private var currentFrames: [NSImage] = []
    private var currentFrameIndex = 0

    private(set) var currentFrameImage: NSImage?
    private(set) var currentFrameName = ""
    private(set) var currentFrameInterval: TimeInterval = 1.0 / 12.0

    init(
        assets: [BehaviorState: AnimationAsset] = [:],
        frames: [BehaviorState: [NSImage]] = [:],
        frameIntervals: [BehaviorState: TimeInterval] = [:]
    ) {
        self.assets = assets
        self.frames = frames
        self.frameIntervals = frameIntervals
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

        currentAsset = asset
        currentFrames = actionFrames
        currentFrameIndex = 0
        currentFrameImage = firstFrame
        currentFrameName = asset.resourceName
        currentFrameInterval = frameIntervals[action] ?? (1.0 / max(asset.frameRate, 1.0))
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
