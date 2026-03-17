import Foundation

struct PetSettingsStore {
    static let storageKey = "pet-settings"

    let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func save(_ settings: PetSettings) throws {
        let data = try encoder.encode(settings)
        userDefaults.set(data, forKey: Self.storageKey)
    }

    func load() throws -> PetSettings {
        guard let data = userDefaults.data(forKey: Self.storageKey) else {
            return .defaults
        }

        do {
            return try decoder.decode(PetSettings.self, from: data)
        } catch {
            return .defaults
        }
    }
}
