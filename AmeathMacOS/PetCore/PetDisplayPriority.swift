enum PetDisplayPriority: String, Codable, Equatable {
    case desktop
    case floating
    case screenSaver
}

enum WanderIdleStayMode: String, Codable, Equatable {
    case alwaysMove
    case randomPause
    case alwaysPause
}
