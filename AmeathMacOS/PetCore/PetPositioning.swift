import CoreGraphics

enum PetPositioning {
    static func clamp(_ point: CGPoint, petSize: CGSize, visibleFrame: CGRect) -> CGPoint {
        CGPoint(
            x: min(max(point.x, visibleFrame.minX), visibleFrame.maxX - petSize.width),
            y: min(max(point.y, visibleFrame.minY), visibleFrame.maxY - petSize.height)
        )
    }
}
