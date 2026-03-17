import CoreGraphics

enum PetDragController {
    static func updatedOrigin(
        initialOrigin: CGPoint,
        dragStart: CGPoint,
        currentPoint: CGPoint
    ) -> CGPoint {
        CGPoint(
            x: initialOrigin.x + (currentPoint.x - dragStart.x),
            y: initialOrigin.y + (currentPoint.y - dragStart.y)
        )
    }
}
