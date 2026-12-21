import AppKit
import XCTest

@testable import ClickThru

final class ClickThruMenuTests: XCTestCase {
    @MainActor func testExclusionsUseTheAppAtMenuOpenAndCanBeRemovedWhileClickThroughIsBlocked() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let preferences = ClickThruPreferences(defaults: defaults)
        preferences.isEnabled = false
        let browser = (identifier: "example.browser", name: "Browser")
        var activeApp = browser
        let clickThruMenu = ClickThruMenu(
            openAccessibilitySettings: {}, toggleClickThrough: {},
            frontmostApp: { activeApp },
            excludedApps: { preferences.excludedApps },
            setExcludedApp: { preferences.excludedApps[$0] = $1 })

        clickThruMenu.update(status: .permissionRequired, enabled: preferences.isEnabled)
        clickThruMenu.menu.delegate?.menuNeedsUpdate?(clickThruMenu.menu)
        let submenu = try XCTUnwrap(clickThruMenu.menu.item(withTitle: "Excluded Apps")?.submenu)
        XCTAssertEqual(submenu.items.map(\.title), ["Exclude Browser"])

        activeApp = (identifier: "example.editor", name: "Editor")
        try choose("Exclude Browser", in: submenu)
        XCTAssertEqual(preferences.excludedApps, [browser.identifier: browser.name])
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Accessibility access is required"))

        clickThruMenu.update(status: .off, enabled: preferences.isEnabled)
        clickThruMenu.menu.delegate?.menuNeedsUpdate?(clickThruMenu.menu)
        XCTAssertNotNil(submenu.item(withTitle: "Exclude Editor"))
        try choose("Remove Browser", in: submenu)
        XCTAssertTrue(preferences.excludedApps.isEmpty)
        XCTAssertFalse(preferences.isEnabled)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Click-through is off"))
    }

    @MainActor func testMissingAccessExplainsThePermissionAndOffersSettings() {
        let clickThruMenu = makeMenu()

        clickThruMenu.update(status: .permissionRequired, enabled: true)

        XCTAssertEqual(clickThruMenu.menu.items.first?.title, "Accessibility access is required")
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Add or turn on ClickThru in Accessibility settings."))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Open Accessibility Settings"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Start at Login"))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: "Quit ClickThru"))
    }

    @MainActor func testMenuShowsGrantRevocationAndRecoveryWhileClickThroughStaysOff() {
        let clickThruMenu = makeMenu()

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
        let clickThruMenu = makeMenu(toggleClickThrough: { requestedToggle = true })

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

    @MainActor private func makeMenu(toggleClickThrough: @escaping () -> Void = {}) -> ClickThruMenu {
        ClickThruMenu(
            openAccessibilitySettings: {}, toggleClickThrough: toggleClickThrough,
            frontmostApp: { nil }, excludedApps: { [:] }, setExcludedApp: { _, _ in })
    }

    @MainActor private func choose(_ title: String, in menu: NSMenu) throws {
        let item = try XCTUnwrap(menu.item(withTitle: title))
        let action = try XCTUnwrap(item.action)
        XCTAssertTrue(NSApplication.shared.sendAction(action, to: item.target, from: item))
    }
}
