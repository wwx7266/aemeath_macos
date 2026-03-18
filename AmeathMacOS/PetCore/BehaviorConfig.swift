import Foundation

struct BehaviorConfig {
    let followDistance: Double
    let curiosityDistance: Double
    let restTriggerIdleTime: TimeInterval
    let followStep: Double
    let curiousStep: Double
    let wanderStep: Double
    let targetThreshold: Double

    static let test = BehaviorConfig(
        followDistance: 180,
        curiosityDistance: 90,
        restTriggerIdleTime: 20,
        followStep: 18,
        curiousStep: 10,
        wanderStep: 8,
        targetThreshold: 14
    )

    static let live = BehaviorConfig(
        followDistance: 180,
        curiosityDistance: 90,
        restTriggerIdleTime: 3,
        followStep: 22,
        curiousStep: 12,
        wanderStep: 6,
        targetThreshold: 12
    )
}
