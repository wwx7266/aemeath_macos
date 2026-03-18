import AppKit

final class PetWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class PetWindowController: NSWindowController {
    private let settingsStore: PetSettingsStore
    private let animator: PetAnimator
    private let hostingView = PetHostingView(frame: NSRect(x: 0, y: 0, width: 160, height: 160))

    private var animationTimer: Timer?
    private var dragInitialOrigin: CGPoint?
    private var dragStartMouseLocation: CGPoint?
    private var currentSettings: PetSettings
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
        animator: PetAnimator? = nil
    ) {
        self.settingsStore = settingsStore
        self.currentSettings = (try? settingsStore.load()) ?? .defaults

        let assetLoader = AnimationAssetLoader()
        let frameLoader = GIFFrameLoader()
        let states: [BehaviorState] = [.idle, .wander, .follow, .rest, .drag]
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
        self.animator = animator ?? PetAnimator(assets: assets, frames: frames, frameIntervals: frameIntervals)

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
        self.animator.play(.idle)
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

    @objc
    private func handlePan(_ recognizer: NSPanGestureRecognizer) {
        guard let window else {
            return
        }

        switch recognizer.state {
        case .began:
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
            animator.play(.idle)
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
        animator.tick()
        syncHostingView()
    }

    private func syncHostingView() {
        hostingView.frameName = animator.currentFrameName
        hostingView.frameImage = animator.currentFrameImage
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
