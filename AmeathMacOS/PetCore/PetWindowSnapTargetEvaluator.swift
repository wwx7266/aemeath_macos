import CoreGraphics

struct PetWindowSnapTargetEvaluator {
    func snapOrigin(for windowFrame: CGRect, petSize: CGSize, visibleFrame: CGRect) -> CGPoint? {
        let origin = CGPoint(
            x: windowFrame.maxX - petSize.width,
            y: windowFrame.maxY - petSize.height + 5
        )

        guard
            origin.x >= visibleFrame.minX,
            origin.y >= visibleFrame.minY,
            origin.x <= visibleFrame.maxX - petSize.width,
            origin.y <= visibleFrame.maxY - petSize.height
        else {
            return nil
        }

        return origin
    }
}
