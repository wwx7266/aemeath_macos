import Foundation
import XCTest
@testable import AmeathMacOS

final class PetSettingsStoreTests: XCTestCase {
    func test_roundTripsSettings() throws {
        let suiteName = "PetSettingsStoreTests.roundTrip"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        let store = PetSettingsStore(userDefaults: userDefaults)
        var settings = PetSettings.defaults
        settings.followMouse = true
        settings.clickThrough = true
        settings.displayPriority = .desktop
        settings.wanderIdleStayMode = .alwaysMove
        settings.screenSnapEnabled = true

        try store.save(settings)
        let loaded = try store.load()

        XCTAssertEqual(loaded, settings)
    }

    func test_loadFallsBackToDefaultsWhenStoredDataIsInvalid() throws {
        let suiteName = "PetSettingsStoreTests.invalid"
        let userDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        let store = PetSettingsStore(userDefaults: userDefaults)
        userDefaults.set(Data("not-json".utf8), forKey: PetSettingsStore.storageKey)

        let loaded = try store.load()

        XCTAssertEqual(loaded, .defaults)
    }
}
