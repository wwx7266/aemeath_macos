import CoreGraphics

struct PetMotionSnapshot: Equatable {
    let state: BehaviorState
    let target: CGPoint?
}
