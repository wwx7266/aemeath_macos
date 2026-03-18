import CoreGraphics

enum PetDragController {
    static func updatedOrigin(
        initialOrigin: CGPoint,
        dragStartLocation: CGPoint,
        currentMouseLocation: CGPoint
    ) -> CGPoint {
        CGPoint(
            x: initialOrigin.x + (currentMouseLocation.x - dragStartLocation.x),
            y: initialOrigin.y + (currentMouseLocation.y - dragStartLocation.y)
        )
    }
}
