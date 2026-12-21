import AppKit
import XCTest

@testable import ClickThru

final class ClickThruMenuTests: XCTestCase {
    @MainActor func testExclusionsUseTheAppAtMenuOpenAndCanBeRemovedWhileClickThroughIsBlocked() throws {
        let launch = isolatedPreferenceLauncher()
        let preferences = try launch()
        preferences.isEnabled = false
        let browser = TestApps.browser
        var activeApp = browser
        let clickThruMenu = ClickThruMenu(
            openAccessibilitySettings: {}, toggleClickThrough: {},
            frontmostApp: { activeApp },
            excludedApps: { preferences.excludedApps },
            updateExclusions: preferences.updateExclusions)

        clickThruMenu.update(status: .permissionRequired, enabled: preferences.isEnabled)
        clickThruMenu.menu.delegate?.menuNeedsUpdate?(clickThruMenu.menu)
        let submenu = try XCTUnwrap(clickThruMenu.menu.item(withTitle: TestMenuTitles.excludedApps)?.submenu)
        XCTAssertEqual(submenu.items.map(\.title), [TestMenuTitles.excludeBrowser])

        activeApp = TestApps.editor
        try choose(TestMenuTitles.excludeBrowser, in: submenu)
        XCTAssertEqual(preferences.excludedApps, [browser.bundleIdentifier: browser.name])
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessRequired))

        clickThruMenu.update(status: .off, enabled: preferences.isEnabled)
        clickThruMenu.menu.delegate?.menuNeedsUpdate?(clickThruMenu.menu)
        XCTAssertNotNil(submenu.item(withTitle: TestMenuTitles.excludeEditor))
        try choose(TestMenuTitles.removeBrowser, in: submenu)
        XCTAssertTrue(preferences.excludedApps.isEmpty)
        XCTAssertFalse(preferences.isEnabled)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.clickThroughOff))
    }

    @MainActor func testMissingAccessExplainsThePermissionAndOffersSettings() {
        let clickThruMenu = makeMenu()

        clickThruMenu.update(status: .permissionRequired, enabled: true)

        XCTAssertEqual(clickThruMenu.menu.items.first?.title, TestMenuTitles.accessRequired)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessInstructions))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.openAccessibilitySettings))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.startAtLogin))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.quit))
    }

    @MainActor func testMenuShowsGrantRevocationAndRecoveryWhileClickThroughStaysOff() {
        let clickThruMenu = makeMenu()

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessGranted))
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.clickThroughOff))

        clickThruMenu.update(status: .permissionRequired, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessRequired))
        XCTAssertNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessGranted))

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.accessGranted))
    }

    @MainActor func testEnableItemReflectsTheSavedChoiceAndInvokesTheToggle() throws {
        var requestedToggle = false
        let clickThruMenu = makeMenu(toggleClickThrough: { requestedToggle = true })

        clickThruMenu.update(status: .running, enabled: true)
        let enableItem = try XCTUnwrap(clickThruMenu.menu.item(withTitle: TestMenuTitles.enableClickThrough))
        XCTAssertEqual(enableItem.state, .on)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.clickThroughOn))
        clickThruMenu.menu.performActionForItem(at: clickThruMenu.menu.index(of: enableItem))
        XCTAssertTrue(requestedToggle)

        clickThruMenu.update(status: .off, enabled: false)
        XCTAssertEqual(enableItem.state, .off)
        XCTAssertNotNil(clickThruMenu.menu.item(withTitle: TestMenuTitles.clickThroughOff))
    }

    @MainActor func testEveryStatusHasAnIconWhenTheSlashedPointerIsUnavailable() {
        let availableSymbol: (String, String?) -> NSImage? = { name, description in
            guard name != TestMenuIcons.slashedPointer else { return nil }
            return NSImage(systemSymbolName: name, accessibilityDescription: description)
        }

        for status: ClickThruStatus in [.running, .off, .permissionRequired, .unavailable] {
            XCTAssertNotNil(ClickThruMenu.statusImage(for: status, loadSymbol: availableSymbol))
        }
    }

    @MainActor private func makeMenu(toggleClickThrough: @escaping () -> Void = {}) -> ClickThruMenu {
        ClickThruMenu(
            openAccessibilitySettings: {}, toggleClickThrough: toggleClickThrough,
            frontmostApp: { nil }, excludedApps: { [:] }, updateExclusions: { _ in })
    }

    @MainActor private func choose(_ title: String, in menu: NSMenu) throws {
        let item = try XCTUnwrap(menu.item(withTitle: title))
        let action = try XCTUnwrap(item.action)
        XCTAssertTrue(NSApplication.shared.sendAction(action, to: item.target, from: item))
    }
}
