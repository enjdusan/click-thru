import AppKit
import XCTest

@testable import ClickThru

final class ClickThruMenuTests: XCTestCase {
    @MainActor
    func testMissingAccessExplainsThePermissionAndOffersSettings() {
        let clickThruMenu = ClickThruMenu(openAccessibilitySettings: {})

        clickThruMenu.update(hasAccessibilityAccess: false)

        XCTAssertEqual(clickThruMenu.menu.items.first?.title, "Accessibility access is required")
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Add or turn on ClickThru in Accessibility settings."))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Open Accessibility Settings"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Start at Login"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Quit ClickThru"))
    }

    @MainActor
    func testMenuShowsGrantRevocationAndRecoveryWhileClickThroughStaysOff() {
        let clickThruMenu = ClickThruMenu(openAccessibilitySettings: {})

        clickThruMenu.update(hasAccessibilityAccess: true)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Click-through is not running"))

        clickThruMenu.update(hasAccessibilityAccess: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access is required"))
        XCTAssertNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))

        clickThruMenu.update(hasAccessibilityAccess: true)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))
    }
}
