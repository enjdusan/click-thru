import AppKit
import XCTest

@testable import ClickThru

final class ClickThruMenuTests: XCTestCase {
    @MainActor func testMissingAccessExplainsThePermissionAndOffersSettings() {
        let clickThruMenu = ClickThruMenu(openAccessibilitySettings: {}, toggleClickThrough: {})

        clickThruMenu.update(status: .permissionRequired, enabled: true)

        XCTAssertEqual(clickThruMenu.menu.items.first?.title, "Accessibility access is required")
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Add or turn on ClickThru in Accessibility settings."))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Open Accessibility Settings"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Start at Login"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Quit ClickThru"))
    }

    @MainActor func testMenuShowsGrantRevocationAndRecoveryWhileClickThroughStaysOff() {
        let clickThruMenu = ClickThruMenu(openAccessibilitySettings: {}, toggleClickThrough: {})

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Click-through is off"))

        clickThruMenu.update(status: .permissionRequired, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access is required"))
        XCTAssertNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access granted"))
    }

    @MainActor func testEnableItemReflectsTheSavedChoiceAndInvokesTheToggle() {
        var requestedToggle = false
        let clickThruMenu = ClickThruMenu(openAccessibilitySettings: {}, toggleClickThrough: { requestedToggle = true })

        clickThruMenu.update(status: .running, enabled: true)
        guard let enableItem = clickThruMenu.menu.item(withTitle: "Enable ClickThru") else {
            return XCTFail("Missing the enable item")
        }
        XCTAssertEqual(enableItem.state, .on)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Click-through is on"))
        clickThruMenu.menu.performActionForItem(at: clickThruMenu.menu.index(of: enableItem))
        XCTAssertTrue(requestedToggle)

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertEqual(enableItem.state, .off)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Click-through is off"))
    }
}
