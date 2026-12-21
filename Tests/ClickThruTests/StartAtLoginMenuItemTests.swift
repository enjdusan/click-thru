import AppKit
import XCTest

@testable import ClickThru

final class StartAtLoginMenuItemTests: XCTestCase {
    private enum LoginChangeError: Error {
        case denied
    }

    @MainActor
    func testMenuUsesSavedLoginSettingAcrossLaunches() throws {
        var savedSetting = false
        let firstLaunchItem = StartAtLoginMenuItem(
            isEnabled: { savedSetting },
            setEnabled: { savedSetting = $0 }
        )
        XCTAssertEqual(firstLaunchItem.item.state, .off)
        XCTAssertFalse(savedSetting)

        try choose(firstLaunchItem.item)
        XCTAssertEqual(firstLaunchItem.item.state, .on)

        let nextLaunchItem = StartAtLoginMenuItem(
            isEnabled: { savedSetting },
            setEnabled: { savedSetting = $0 }
        )
        XCTAssertEqual(nextLaunchItem.item.state, .on)

        try choose(nextLaunchItem.item)
        XCTAssertEqual(nextLaunchItem.item.state, .off)
        XCTAssertFalse(savedSetting)
    }

    @MainActor
    func testMenuStaysOffWhenMacOSDeniesTheChange() throws {
        let startAtLogin = StartAtLoginMenuItem(
            isEnabled: { false },
            setEnabled: { _ in throw LoginChangeError.denied }
        )

        try choose(startAtLogin.item)

        XCTAssertEqual(startAtLogin.item.state, .off)
    }

    @MainActor
    private func choose(_ item: NSMenuItem) throws {
        let action = try XCTUnwrap(item.action)
        XCTAssertTrue(NSApplication.shared.sendAction(action, to: item.target, from: item))
    }
}
