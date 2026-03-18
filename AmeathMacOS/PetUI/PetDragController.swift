import CoreGraphics

enum PetDragController {
    static func updatedOrigin(
        initialOrigin: CGPoint,
        translation: CGSize
    ) -> CGPoint {
        CGPoint(
            x: initialOrigin.x + translation.width,
            y: initialOrigin.y + translation.height
        )
    }
}
