import AppKit

enum PetPlaceholderRenderer {
    static func image(frameName: String, size: NSSize) -> NSImage {
        let image = NSImage(size: size)
        image.lockFocus()

        NSColor.clear.setFill()
        NSBezierPath(rect: NSRect(origin: .zero, size: size)).fill()

        let bounds = NSRect(origin: .zero, size: size)
        let palette = palette(for: frameName)
        let bodyRect = bounds.insetBy(dx: 22, dy: 18)
        let bodyPath = NSBezierPath(roundedRect: bodyRect, xRadius: 34, yRadius: 34)
        palette.body.setFill()
        bodyPath.fill()

        let faceRect = bodyRect.insetBy(dx: 18, dy: 28)
        let facePath = NSBezierPath(roundedRect: faceRect, xRadius: 28, yRadius: 28)
        palette.face.setFill()
        facePath.fill()

        drawEar(
            in: NSRect(x: bodyRect.minX + 18, y: bodyRect.maxY - 38, width: 28, height: 36),
            color: palette.body
        )
        drawEar(
            in: NSRect(x: bodyRect.maxX - 46, y: bodyRect.maxY - 38, width: 28, height: 36),
            color: palette.body
        )

        drawEye(at: CGPoint(x: faceRect.midX - 22, y: faceRect.midY + 8), color: palette.eye)
        drawEye(at: CGPoint(x: faceRect.midX + 22, y: faceRect.midY + 8), color: palette.eye)
        drawMouth(in: faceRect, color: palette.eye)
        drawCheek(at: CGPoint(x: faceRect.midX - 36, y: faceRect.midY - 6), color: palette.cheek)
        drawCheek(at: CGPoint(x: faceRect.midX + 36, y: faceRect.midY - 6), color: palette.cheek)

        image.unlockFocus()
        return image
    }

    private static func drawEar(in rect: NSRect, color: NSColor) {
        let path = NSBezierPath()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.line(to: CGPoint(x: rect.minX, y: rect.minY))
        path.line(to: CGPoint(x: rect.maxX, y: rect.minY + 8))
        path.close()
        color.setFill()
        path.fill()
    }

    private static func drawEye(at point: CGPoint, color: NSColor) {
        let eyeRect = NSRect(x: point.x - 5, y: point.y - 5, width: 10, height: 10)
        let eyePath = NSBezierPath(ovalIn: eyeRect)
        color.setFill()
        eyePath.fill()
    }

    private static func drawCheek(at point: CGPoint, color: NSColor) {
        let cheekRect = NSRect(x: point.x - 7, y: point.y - 4, width: 14, height: 8)
        let cheekPath = NSBezierPath(ovalIn: cheekRect)
        color.setFill()
        cheekPath.fill()
    }

    private static func drawMouth(in rect: NSRect, color: NSColor) {
        let mouth = NSBezierPath()
        mouth.lineWidth = 3
        mouth.move(to: CGPoint(x: rect.midX - 14, y: rect.midY - 18))
        mouth.curve(
            to: CGPoint(x: rect.midX + 14, y: rect.midY - 18),
            controlPoint1: CGPoint(x: rect.midX - 8, y: rect.midY - 30),
            controlPoint2: CGPoint(x: rect.midX + 8, y: rect.midY - 30)
        )
        color.setStroke()
        mouth.stroke()
    }

    private static func palette(for frameName: String) -> Palette {
        if frameName.contains("follow") {
            return Palette(
                body: NSColor(calibratedRed: 0.38, green: 0.58, blue: 0.96, alpha: 0.96),
                face: NSColor(calibratedRed: 0.90, green: 0.96, blue: 1.0, alpha: 0.98),
                eye: NSColor(calibratedWhite: 0.16, alpha: 1.0),
                cheek: NSColor(calibratedRed: 1.0, green: 0.74, blue: 0.76, alpha: 0.9)
            )
        }

        if frameName.contains("rest") {
            return Palette(
                body: NSColor(calibratedRed: 0.52, green: 0.49, blue: 0.74, alpha: 0.96),
                face: NSColor(calibratedRed: 0.93, green: 0.92, blue: 1.0, alpha: 0.98),
                eye: NSColor(calibratedWhite: 0.2, alpha: 1.0),
                cheek: NSColor(calibratedRed: 0.86, green: 0.72, blue: 0.93, alpha: 0.9)
            )
        }

        if frameName.contains("wander") {
            return Palette(
                body: NSColor(calibratedRed: 0.35, green: 0.76, blue: 0.66, alpha: 0.96),
                face: NSColor(calibratedRed: 0.92, green: 1.0, blue: 0.98, alpha: 0.98),
                eye: NSColor(calibratedWhite: 0.16, alpha: 1.0),
                cheek: NSColor(calibratedRed: 1.0, green: 0.82, blue: 0.76, alpha: 0.9)
            )
        }

        return Palette(
            body: NSColor(calibratedRed: 0.98, green: 0.67, blue: 0.46, alpha: 0.96),
            face: NSColor(calibratedRed: 1.0, green: 0.96, blue: 0.92, alpha: 0.98),
            eye: NSColor(calibratedWhite: 0.16, alpha: 1.0),
            cheek: NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.78, alpha: 0.9)
        )
    }
}

private struct Palette {
    let body: NSColor
    let face: NSColor
    let eye: NSColor
    let cheek: NSColor
}
