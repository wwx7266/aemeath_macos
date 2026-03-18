import AppKit
import XCTest
@testable import AmeathMacOS

final class PetControlMenuBuilderTests: XCTestCase {
    func test_buildStatusMenuContainsExpectedItems() {
        let menu = PetControlMenuBuilder.buildMenu(
            isVisible: true,
            isPaused: false,
            followMouse: true,
            clickThrough: false,
            target: nil,
            actionMap: .statusBar
        )

        XCTAssertEqual(menu.items.map(\.title), ["隐藏", "暂停", "跟随鼠标", "鼠标穿透", "", "设置", "退出"])
        XCTAssertEqual(menu.items[2].state, .on)
        XCTAssertEqual(menu.items[3].state, .off)
    }

    func test_buildMainMenuContainsPetControlsSubmenu() throws {
        let menu = PetControlMenuBuilder.buildMainMenu(
            isVisible: false,
            isPaused: true,
            followMouse: false,
            clickThrough: true,
            target: nil,
            actionMap: .mainMenu
        )

        XCTAssertEqual(menu.items.map(\.title), ["AmeathMacOS", "Ameath"])
        let submenuTitles = menu.items.compactMap(\.submenu?.title)
        XCTAssertTrue(submenuTitles.contains("Ameath"))

        let petMenuItem = try XCTUnwrap(menu.items.first(where: { $0.submenu?.title == "Ameath" }))
        let petTitles = petMenuItem.submenu?.items.map(\.title)
        XCTAssertEqual(petTitles, ["显示", "继续", "跟随鼠标", "鼠标穿透", "", "设置", "退出"])
        XCTAssertEqual(petMenuItem.submenu?.items[3].state, .on)
    }
}
