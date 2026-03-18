import CoreGraphics

struct PetSnapZoneEvaluator {
    let tolerance: CGFloat

    init(tolerance: CGFloat = 24) {
        self.tolerance = tolerance
    }

    func isSnapped(origin: CGPoint, petSize: CGSize, visibleFrame: CGRect) -> Bool {
        let nearRightEdge = abs((origin.x + petSize.width) - visibleFrame.maxX) <= tolerance
        let nearTopEdge = abs((origin.y + petSize.height) - visibleFrame.maxY) <= tolerance
        return nearRightEdge && nearTopEdge
    }
}
