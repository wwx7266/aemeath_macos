struct PetAnimationSelector {
    private let idleVariants = ["idle1", "idle2", "idle3", "idle4"]
    private let screenVariants = ["screen1", "screen2", "screen3", "screen4"]

    func resourceName(for state: BehaviorState, isSnapped: Bool, variantIndex: Int) -> String {
        switch state {
        case .wander, .follow, .curious:
            return "move"
        case .drag:
            return "drag"
        case .idle, .rest:
            let variants = isSnapped ? screenVariants : idleVariants
            let index = abs(variantIndex) % variants.count
            return variants[index]
        }
    }
}
