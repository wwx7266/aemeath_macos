import Foundation

struct BehaviorConfig {
    let followDistance: Double
    let curiosityDistance: Double
    let restTriggerIdleTime: TimeInterval

    static let test = BehaviorConfig(
        followDistance: 180,
        curiosityDistance: 90,
        restTriggerIdleTime: 20
    )
}
