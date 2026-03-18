import CoreGraphics

struct PetWindowSnapTargetEvaluator {
    func snapOrigin(for windowFrame: CGRect, petSize: CGSize, visibleFrame: CGRect) -> CGPoint? {
        let candidates = [
            CGPoint(
                x: windowFrame.maxX - petSize.width,
                y: windowFrame.maxY + 5
            ),
            CGPoint(
                x: windowFrame.maxX - petSize.width,
                y: windowFrame.maxY - petSize.height + 15
            ),
            CGPoint(
                x: windowFrame.maxX + 5,
                y: windowFrame.maxY - petSize.height
            )
        ]

        for origin in candidates {
            guard
                origin.x >= visibleFrame.minX,
                origin.y >= visibleFrame.minY,
                origin.x <= visibleFrame.maxX - petSize.width,
                origin.y <= visibleFrame.maxY - petSize.height
            else {
                continue
            }

            return origin
        }

        return nil
    }
}
