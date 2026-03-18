struct PetAnimationSelector {
    private let idleVariants = ["idle1", "idle2", "idle3", "idle4"]
    private let screenVariants = ["screen1", "screen2", "screen3", "screen4"]

    func resourceName(
        for state: BehaviorState,
        isPaused: Bool,
        isSnapped: Bool,
        usesVariantPool: Bool,
        variantIndex: Int
    ) -> String {
        if isPaused {
            if isSnapped {
                if usesVariantPool {
                    let index = abs(variantIndex) % screenVariants.count
                    return screenVariants[index]
                }
                return "screen1"
            }

            if usesVariantPool {
                let index = abs(variantIndex) % idleVariants.count
                return idleVariants[index]
            }
            return "idle2"
        }

        switch state {
        case .wander, .follow, .curious:
            return "move"
        case .drag:
            return "drag"
        case .idle, .rest:
            let index = abs(variantIndex) % idleVariants.count
            return idleVariants[index]
        }
    }
}
