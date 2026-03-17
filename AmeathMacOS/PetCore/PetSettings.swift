struct PetSettings: Codable, Equatable {
    var scale: Double
    var opacity: Double
    var isVisible: Bool
    var launchAtLogin: Bool
    var lastKnownX: Double
    var lastKnownY: Double

    static let defaults = PetSettings(
        scale: 1.0,
        opacity: 1.0,
        isVisible: true,
        launchAtLogin: false,
        lastKnownX: 300,
        lastKnownY: 300
    )
}
