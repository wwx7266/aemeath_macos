enum BehaviorState: Equatable {
    case idle
    case wander
    case follow
    case curious
    case rest
    case drag

    var resourceDirectoryName: String {
        switch self {
        case .idle:
            return "idle"
        case .wander:
            return "wander"
        case .follow:
            return "follow"
        case .curious:
            return "follow"
        case .rest:
            return "rest"
        case .drag:
            return "drag"
        }
    }
}
