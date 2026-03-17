import AppKit

final class PetHostingView: NSView {
    var frameName: String = "" {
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

        let bubbleRect = bounds.insetBy(dx: 12, dy: 12)
        let bubblePath = NSBezierPath(roundedRect: bubbleRect, xRadius: 24, yRadius: 24)
        NSColor(calibratedWhite: 0.14, alpha: 0.85).setFill()
        bubblePath.fill()

        let text = frameName.isEmpty ? "ameath" : frameName
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedSystemFont(ofSize: 16, weight: .medium),
            .foregroundColor: NSColor.white,
            .paragraphStyle: paragraph
        ]

        let textRect = NSRect(
            x: bubbleRect.minX,
            y: bubbleRect.midY - 10,
            width: bubbleRect.width,
            height: 20
        )
        text.draw(in: textRect, withAttributes: attributes)
    }
}
