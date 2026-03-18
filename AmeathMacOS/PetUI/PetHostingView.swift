import AppKit

final class PetHostingView: NSView {
    var frameName: String = "" {
        didSet {
            needsDisplay = true
        }
    }

    var frameImage: NSImage? {
        didSet {
            needsDisplay = true
        }
    }

    override var isOpaque: Bool {
        false
    }

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.backgroundColor = .clear
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.clear.setFill()
        dirtyRect.fill()
        if let frameImage {
            frameImage.draw(in: bounds)
            return
        }
        let renderedFrame = frameName.isEmpty ? "idle-placeholder-1" : frameName
        let image = PetPlaceholderRenderer.image(frameName: renderedFrame, size: bounds.size)
        image.draw(in: bounds)
    }
}
