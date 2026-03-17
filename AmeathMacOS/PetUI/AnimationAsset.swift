struct AnimationAsset: Decodable, Equatable {
    let frameRate: Double
    let loops: Bool
    let anchorX: Double
    let anchorY: Double
    let frameNames: [String]
}
