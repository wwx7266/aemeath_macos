import AppKit

final class PetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class PetWindowController: NSWindowController {
    private enum PausedPresentationPhase {
        case base
        case variant
    }

    private let settingsStore: PetSettingsStore
    private let animator: PetAnimator
    private let behaviorEngine: BehaviorEngine
    private let foregroundWindowProvider: ForegroundWindowFrameProviding
    private let animationSelector = PetAnimationSelector()
    private let snapTargetEvaluator = PetWindowSnapTargetEvaluator()
    private let hostingView = PetHostingView(frame: NSRect(x: 0, y: 0, width: 160, height: 160))

    private var animationTimer: Timer?
    private var dragInitialOrigin: CGPoint?
    private var dragStartMouseLocation: CGPoint?
    private var currentSettings: PetSettings
    private var currentBehaviorState: BehaviorState = .idle
    private var motionTarget: CGPoint?
    private var lastMotionUpdate = Date()
    private var idleStartDate = Date()
    private var restUntil: Date?
    private var currentVariantIndex = 0
    private var snapReturnOrigin: CGPoint?
    private var isPointerInteracting = false
    private var pausedPresentationPhase: PausedPresentationPhase = .base
    private var pausedPhaseDeadline: Date?
    private var lastPausedSnapState: Bool?
    private(set) var isPaused = false

    var isPetVisible: Bool {
        window?.isVisible ?? false
    }

    var followMouseEnabled: Bool {
        currentSettings.followMouse
    }

    var clickThroughEnabled: Bool {
        currentSettings.clickThrough
    }

    var currentSettingsSnapshot: PetSettings {
        currentSettings
    }

    init(
        settingsStore: PetSettingsStore = PetSettingsStore(userDefaults: .standard),
        animator: PetAnimator? = nil,
        foregroundWindowProvider: ForegroundWindowFrameProviding = FrontmostWindowFrameProvider()
    ) {
        self.settingsStore = settingsStore
        self.currentSettings = (try? settingsStore.load()) ?? .defaults
        self.behaviorEngine = BehaviorEngine(config: .live)
        self.foregroundWindowProvider = foregroundWindowProvider

        let assetLoader = AnimationAssetLoader()
        let frameLoader = GIFFrameLoader()
        let states: [BehaviorState] = [.idle, .wander, .follow, .curious, .rest, .drag]
        let assets: [BehaviorState: AnimationAsset] = Dictionary(uniqueKeysWithValues: states.compactMap { state in
            guard let asset = try? assetLoader.loadAsset(for: state) else {
                return nil
            }
            return (state, asset)
        })
        let frames: [BehaviorState: [NSImage]] = Dictionary(uniqueKeysWithValues: assets.compactMap { state, asset in
            guard let decoded = try? frameLoader.loadFrames(named: asset.resourceName) else {
                return nil
            }
            return (state, decoded.images)
        })
        let frameIntervals: [BehaviorState: TimeInterval] = Dictionary(uniqueKeysWithValues: assets.compactMap { state, asset in
            guard let decoded = try? frameLoader.loadFrames(named: asset.resourceName) else {
                return nil
            }
            return (state, decoded.frameDelay)
        })
        let namedResourceNames = ["idle1", "idle2", "idle3", "idle4", "screen1", "screen2", "screen3", "screen4", "move", "drag"]
        let namedFrames: [String: [NSImage]] = Dictionary(uniqueKeysWithValues: namedResourceNames.compactMap { resourceName in
            guard let decoded = try? frameLoader.loadFrames(named: resourceName) else {
                return nil
            }
            return (resourceName, decoded.images)
        })
        let namedFrameIntervals: [String: TimeInterval] = Dictionary(uniqueKeysWithValues: namedResourceNames.compactMap { resourceName in
            guard let decoded = try? frameLoader.loadFrames(named: resourceName) else {
                return nil
            }
            return (resourceName, decoded.frameDelay)
        })
        let namedAssets: [String: AnimationAsset] = Dictionary(uniqueKeysWithValues: namedFrames.keys.map { resourceName in
            (
                resourceName,
                AnimationAsset(
                    frameRate: 12,
                    loops: true,
                    anchorX: 0.5,
                    anchorY: 0.5,
                    resourceName: resourceName
                )
            )
        })
        self.animator = animator ?? PetAnimator(
            assets: assets,
            frames: frames,
            frameIntervals: frameIntervals,
            namedAssets: namedAssets,
            namedFrames: namedFrames,
            namedFrameIntervals: namedFrameIntervals
        )

        let window = PetWindow(
            contentRect: NSRect(x: currentSettings.lastKnownX, y: currentSettings.lastKnownY, width: 160, height: 160),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.level = .floating
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        window.ignoresMouseEvents = currentSettings.clickThrough
        window.level = Self.windowLevel(for: currentSettings.displayPriority)

        super.init(window: window)

        window.contentView = hostingView
        playCurrentPresentation(visibleFrame: window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero)
        syncHostingView()
        scheduleAnimationTimer()

        let pan = NSPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        hostingView.addGestureRecognizer(pan)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    deinit {
        animationTimer?.invalidate()
    }

    func showPet() {
        window?.setFrameOrigin(CGPoint(x: currentSettings.lastKnownX, y: currentSettings.lastKnownY))
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }

    func hidePet() {
        window?.orderOut(nil)
    }

    func setPaused(_ paused: Bool) {
        isPaused = paused
        if paused {
            resetPausedPresentationCycle()
            playCurrentPresentation(visibleFrame: window?.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero)
            syncHostingView()
        } else {
            snapReturnOrigin = nil
            pausedPhaseDeadline = nil
            pausedPresentationPhase = .base
            lastPausedSnapState = nil
        }
    }

    func setFollowMouse(_ enabled: Bool) {
        currentSettings.followMouse = enabled
        try? settingsStore.save(currentSettings)
    }

    func setClickThrough(_ enabled: Bool) {
        currentSettings.clickThrough = enabled
        window?.ignoresMouseEvents = enabled
        try? settingsStore.save(currentSettings)
    }

    func setDisplayPriority(_ priority: PetDisplayPriority) {
        currentSettings.displayPriority = priority
        window?.level = Self.windowLevel(for: priority)
        try? settingsStore.save(currentSettings)
    }

    func apply(settings: PetSettings) {
        let previousSettings = currentSettings
        currentSettings = settings

        if previousSettings.scale != settings.scale {
            let size = NSSize(width: 160 * settings.scale, height: 160 * settings.scale)
            hostingView.frame = NSRect(origin: .zero, size: size)
            window?.setContentSize(size)
        }

        window?.alphaValue = settings.opacity
        window?.ignoresMouseEvents = settings.clickThrough
        window?.level = Self.windowLevel(for: settings.displayPriority)

        try? settingsStore.save(currentSettings)
    }

    func updateBehaviorForTesting(pointerLocation: CGPoint) {
        updateBehavior(pointerLocation: pointerLocation)
    }

    func syncPresentationForTesting(visibleFrame: CGRect, variantIndex: Int) {
        currentVariantIndex = variantIndex
        playCurrentPresentation(visibleFrame: visibleFrame)
        syncHostingView()
    }

    func beginInteractionForTesting() {
        isPointerInteracting = true
    }

    @objc
    private func handlePan(_ recognizer: NSPanGestureRecognizer) {
        guard let window else {
            return
        }

        switch recognizer.state {
        case .began:
            isPointerInteracting = true
            animator.play(.drag)
            syncHostingView()
            dragInitialOrigin = window.frame.origin
            dragStartMouseLocation = NSEvent.mouseLocation
        case .changed:
            guard let dragInitialOrigin, let dragStartMouseLocation else {
                return
            }

            let updatedOrigin = PetDragController.updatedOrigin(
                initialOrigin: dragInitialOrigin,
                dragStartLocation: dragStartMouseLocation,
                currentMouseLocation: NSEvent.mouseLocation
            )
            let visibleFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
            let clamped = PetPositioning.clamp(updatedOrigin, petSize: window.frame.size, visibleFrame: visibleFrame)
            window.setFrameOrigin(clamped)
            persist(position: clamped)
        default:
            isPointerInteracting = false
            currentBehaviorState = .idle
            playCurrentPresentation(visibleFrame: window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero)
            syncHostingView()
            dragInitialOrigin = nil
            dragStartMouseLocation = nil
        }
    }

    func beginDragForTesting(at point: CGPoint) {
        animator.play(.drag)
        syncHostingView()
        dragStartMouseLocation = point
    }

    private func persist(position: CGPoint) {
        currentSettings.lastKnownX = position.x
        currentSettings.lastKnownY = position.y
        try? settingsStore.save(currentSettings)
    }

    private func scheduleAnimationTimer() {
        animationTimer?.invalidate()

        animationTimer = Timer.scheduledTimer(withTimeInterval: animator.currentFrameInterval, repeats: true) { [weak self] _ in
            self?.advanceAnimation()
        }
    }

    private func advanceAnimation() {
        if !isPaused, dragInitialOrigin == nil {
            updateBehavior(pointerLocation: NSEvent.mouseLocation)
        } else if let window {
            updatePausedPresentationPhaseIfNeeded()
            playCurrentPresentation(visibleFrame: window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero)
        }
        animator.tick()
        syncHostingView()
    }

    private func syncHostingView() {
        hostingView.frameName = animator.currentFrameName
        hostingView.frameImage = animator.currentFrameImage
    }

    private func updateBehavior(pointerLocation: CGPoint) {
        guard let window else { return }

        let now = Date()
        let elapsedIdle = now.timeIntervalSince(idleStartDate)
        let visibleFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
        let currentOrigin = window.frame.origin

        let desiredState: BehaviorState
        var target = motionTarget

        if let restUntil, restUntil > now {
            desiredState = .rest
            target = nil
        } else if currentSettings.followMouse {
            let snapshot = behaviorEngine.nextSnapshot(
                current: currentBehaviorState,
                petOrigin: currentOrigin,
                pointerLocation: pointerLocation,
                elapsedIdle: elapsedIdle,
                randomValue: Double.random(in: 0...1)
            )
            desiredState = snapshot.state
            target = snapshot.target
        } else {
            if let target, distance(from: currentOrigin, to: target) > behaviorEngine.config.targetThreshold {
                desiredState = .wander
            } else if elapsedIdle >= behaviorEngine.config.restTriggerIdleTime, Double.random(in: 0...1) >= 0.9 {
                restUntil = now.addingTimeInterval(2)
                desiredState = .rest
                target = nil
            } else {
                desiredState = .wander
                target = randomTarget(in: visibleFrame, petSize: window.frame.size)
            }
        }

        motionTarget = target
        applyBehaviorState(desiredState)

        guard let target else { return }

        let step: Double
        switch desiredState {
        case .follow:
            step = behaviorEngine.config.followStep
        case .curious:
            step = behaviorEngine.config.curiousStep
        case .wander:
            step = behaviorEngine.config.wanderStep
        default:
            return
        }

        let updatedOrigin = stepToward(current: currentOrigin, target: target, step: step)
        let clamped = PetPositioning.clamp(updatedOrigin, petSize: window.frame.size, visibleFrame: visibleFrame)
        window.setFrameOrigin(clamped)
        persist(position: clamped)

        if distance(from: clamped, to: target) <= behaviorEngine.config.targetThreshold {
            motionTarget = nil
            idleStartDate = now
            if !currentSettings.followMouse {
                applyBehaviorState(.idle)
            }
        } else {
            idleStartDate = now
        }

        lastMotionUpdate = now
    }

    private func applyBehaviorState(_ state: BehaviorState) {
        guard currentBehaviorState != state else { return }
        currentBehaviorState = state
        if state == .idle || state == .rest {
            currentVariantIndex = Int.random(in: 0..<4)
        } else {
            currentVariantIndex = 0
        }
        playCurrentPresentation(visibleFrame: window?.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero)
        syncHostingView()
        scheduleAnimationTimer()
    }

    private func playCurrentPresentation(visibleFrame: CGRect) {
        let isSnapped = syncSnapWindowIfNeeded(visibleFrame: visibleFrame)
        if isPaused, lastPausedSnapState != isSnapped {
            resetPausedPresentationCycle()
            lastPausedSnapState = isSnapped
        }
        let resourceName = animationSelector.resourceName(
            for: currentBehaviorState,
            isPaused: isPaused,
            isSnapped: isSnapped,
            usesVariantPool: isPaused && pausedPresentationPhase == .variant,
            variantIndex: currentVariantIndex
        )

        if animator.currentFrameName == resourceName {
            return
        }

        if !animator.playResource(named: resourceName) {
            animator.play(isPaused ? .rest : currentBehaviorState)
        }
        scheduleAnimationTimer()
    }

    @discardableResult
    private func syncSnapWindowIfNeeded(visibleFrame: CGRect) -> Bool {
        guard let window else { return false }

        guard isPaused, currentSettings.screenSnapEnabled else {
            if let snapReturnOrigin {
                window.setFrameOrigin(snapReturnOrigin)
                persist(position: snapReturnOrigin)
                self.snapReturnOrigin = nil
            }
            return false
        }

        guard
            let foregroundFrame = foregroundWindowProvider.frontmostWindowFrame(),
            let snappedOrigin = snapTargetEvaluator.snapOrigin(
                for: foregroundFrame,
                petSize: window.frame.size,
                visibleFrame: visibleFrame
            )
        else {
            guard !isPointerInteracting else {
                return snapReturnOrigin != nil
            }
            if let snapReturnOrigin {
                window.setFrameOrigin(snapReturnOrigin)
                persist(position: snapReturnOrigin)
                self.snapReturnOrigin = nil
            }
            return false
        }

        if snapReturnOrigin == nil {
            snapReturnOrigin = window.frame.origin
        }

        if window.frame.origin != snappedOrigin {
            window.setFrameOrigin(snappedOrigin)
            persist(position: snappedOrigin)
        }

        return true
    }

    private func updatePausedPresentationPhaseIfNeeded(now: Date = Date()) {
        guard isPaused else { return }

        if pausedPhaseDeadline == nil {
            pausedPhaseDeadline = now.addingTimeInterval(Double.random(in: 30...120))
            return
        }

        guard let pausedPhaseDeadline, now >= pausedPhaseDeadline else {
            return
        }

        switch pausedPresentationPhase {
        case .base:
            pausedPresentationPhase = .variant
            currentVariantIndex = Int.random(in: 0..<4)
            self.pausedPhaseDeadline = now.addingTimeInterval(Double.random(in: 4...8))
        case .variant:
            pausedPresentationPhase = .base
            self.pausedPhaseDeadline = now.addingTimeInterval(Double.random(in: 30...120))
        }
    }

    private func resetPausedPresentationCycle() {
        pausedPresentationPhase = .base
        pausedPhaseDeadline = Date().addingTimeInterval(Double.random(in: 30...120))
        currentVariantIndex = 0
    }

    private func stepToward(current: CGPoint, target: CGPoint, step: Double) -> CGPoint {
        let dx = target.x - current.x
        let dy = target.y - current.y
        let distance = hypot(dx, dy)
        guard distance > 0 else { return current }
        let scale = min(step / distance, 1)
        return CGPoint(x: current.x + dx * scale, y: current.y + dy * scale)
    }

    private func distance(from lhs: CGPoint, to rhs: CGPoint) -> Double {
        hypot(rhs.x - lhs.x, rhs.y - lhs.y)
    }

    private func randomTarget(in visibleFrame: CGRect, petSize: CGSize) -> CGPoint {
        CGPoint(
            x: CGFloat.random(in: visibleFrame.minX...(visibleFrame.maxX - petSize.width)),
            y: CGFloat.random(in: visibleFrame.minY...(visibleFrame.maxY - petSize.height))
        )
    }

    private static func windowLevel(for priority: PetDisplayPriority) -> NSWindow.Level {
        switch priority {
        case .desktop:
            return .normal
        case .floating:
            return .floating
        case .screenSaver:
            return .screenSaver
        }
    }
}
