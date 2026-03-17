import Foundation

struct BehaviorEngine {
    let config: BehaviorConfig

    func nextState(
        current: BehaviorState,
        pointerDistance: Double,
        elapsedIdle: TimeInterval,
        randomValue: Double
    ) -> BehaviorState {
        if current == .idle,
           elapsedIdle >= config.restTriggerIdleTime,
           randomValue >= 0.9 {
            return .rest
        }

        if pointerDistance >= config.followDistance {
            return .follow
        }

        return current
    }
}
