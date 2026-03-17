import AppKit

final class PetWindowController: NSWindowController {
    private let settingsStore: PetSettingsStore
    private let animator: PetAnimator
    private let hostingView = PetHostingView(frame: NSRect(x: 0, y: 0, width: 160, height: 160))

    private var dragStartLocation: CGPoint?
    private var dragInitialOrigin: CGPoint?
    private var currentSettings: PetSettings

    init(
        settingsStore: PetSettingsStore = PetSettingsStore(userDefaults: .standard),
        animator: PetAnimator? = nil
    ) {
        self.settingsStore = settingsStore
        self.currentSettings = (try? settingsStore.load()) ?? .defaults

        let assetLoader = AnimationAssetLoader()
        let states: [BehaviorState] = [.idle, .wander, .follow, .rest]
        let assets: [BehaviorState: AnimationAsset] = Dictionary(uniqueKeysWithValues: states.compactMap { state in
            guard let asset = try? assetLoader.loadAsset(for: state) else {
                return nil
            }
            return (state, asset)
        })
        self.animator = animator ?? PetAnimator(assets: assets)

        let window = NSWindow(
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

        super.init(window: window)

        hostingView.frameName = self.animator.currentFrameName
        window.contentView = hostingView
        self.animator.play(.idle)
        hostingView.frameName = self.animator.currentFrameName

        let pan = NSPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        hostingView.addGestureRecognizer(pan)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func showPet() {
        window?.setFrameOrigin(CGPoint(x: currentSettings.lastKnownX, y: currentSettings.lastKnownY))
        showWindow(nil)
        window?.orderFrontRegardless()
    }

    @objc
    private func handlePan(_ recognizer: NSPanGestureRecognizer) {
        guard let window else {
            return
        }

        let location = recognizer.location(in: hostingView)

        switch recognizer.state {
        case .began:
            dragStartLocation = location
            dragInitialOrigin = window.frame.origin
        case .changed:
            guard let dragStartLocation, let dragInitialOrigin else {
                return
            }

            let updatedOrigin = PetDragController.updatedOrigin(
                initialOrigin: dragInitialOrigin,
                dragStart: dragStartLocation,
                currentPoint: location
            )
            let visibleFrame = window.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
            let clamped = PetPositioning.clamp(updatedOrigin, petSize: window.frame.size, visibleFrame: visibleFrame)
            window.setFrameOrigin(clamped)
            persist(position: clamped)
        default:
            dragStartLocation = nil
            dragInitialOrigin = nil
        }
    }

    private func persist(position: CGPoint) {
        currentSettings.lastKnownX = position.x
        currentSettings.lastKnownY = position.y
        try? settingsStore.save(currentSettings)
    }
}
