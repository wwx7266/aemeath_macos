import CoreGraphics
import Foundation

struct BehaviorEngine {
    let config: BehaviorConfig

    func nextSnapshot(
        current: BehaviorState,
        petOrigin: CGPoint,
        pointerLocation: CGPoint,
        elapsedIdle: TimeInterval,
        randomValue: Double
    ) -> PetMotionSnapshot {
        let dx = pointerLocation.x - petOrigin.x
        let dy = pointerLocation.y - petOrigin.y
        let pointerDistance = hypot(dx, dy)

        if current == .idle,
           elapsedIdle >= config.restTriggerIdleTime,
           randomValue >= 0.9 {
            return PetMotionSnapshot(state: .rest, target: nil)
        }

        if pointerDistance >= config.followDistance {
            return PetMotionSnapshot(state: .follow, target: pointerLocation)
        }

        if pointerDistance <= config.curiosityDistance, pointerDistance > 1 {
            return PetMotionSnapshot(state: .curious, target: pointerLocation)
        }

        if current == .rest {
            return PetMotionSnapshot(state: .wander, target: nil)
        }

        return PetMotionSnapshot(state: current, target: current == .follow || current == .curious ? pointerLocation : nil)
    }
}
