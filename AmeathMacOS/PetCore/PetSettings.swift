struct PetSettings: Codable, Equatable {
    var scale: Double
    var opacity: Double
    var isVisible: Bool
    var launchAtLogin: Bool
    var followMouse: Bool
    var clickThrough: Bool
    var displayPriority: PetDisplayPriority
    var wanderIdleStayMode: WanderIdleStayMode
    var screenSnapEnabled: Bool
    var lastKnownX: Double
    var lastKnownY: Double

    static let defaults = PetSettings(
        scale: 1.0,
        opacity: 1.0,
        isVisible: true,
        launchAtLogin: false,
        followMouse: false,
        clickThrough: false,
        displayPriority: .floating,
        wanderIdleStayMode: .alwaysPause,
        screenSnapEnabled: false,
        lastKnownX: 300,
        lastKnownY: 300
    )
}
