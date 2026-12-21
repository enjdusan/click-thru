import Foundation
import XCTest

@testable import ClickThru

final class ClickThruPreferencesTests: XCTestCase {
    func testFirstLaunchFlagPersistsAcrossLaunches() throws {
        let launch = isolatedPreferenceLauncher()

        let preferences = try launch()
        XCTAssertFalse(preferences.hasHandledFirstLaunch)
        preferences.hasHandledFirstLaunch = true

        let nextLaunch = try launch()
        XCTAssertTrue(nextLaunch.hasHandledFirstLaunch)
    }

    func testAppExclusionsStartEmptyAndRememberChangesAcrossLaunches() throws {
        let launch = isolatedPreferenceLauncher()

        let browser = TestApps.browser
        let preferences = try launch()
        XCTAssertTrue(preferences.excludedApps.isEmpty)
        preferences.isEnabled = false
        preferences.updateExclusions(.add(browser))

        let nextLaunch = try launch()
        XCTAssertEqual(nextLaunch.excludedApps, [browser.bundleIdentifier: browser.name])
        XCTAssertFalse(nextLaunch.isEnabled)
        nextLaunch.updateExclusions(.remove(bundleIdentifier: browser.bundleIdentifier))

        let finalLaunch = try launch()
        XCTAssertTrue(finalLaunch.excludedApps.isEmpty)
        XCTAssertFalse(finalLaunch.isEnabled)
    }

    func testClickThroughStartsOnAndRemembersWhenTurnedOff() throws {
        let launch = isolatedPreferenceLauncher()

        let preferences = try launch()
        XCTAssertTrue(preferences.isEnabled)
        preferences.isEnabled = false

        let nextLaunch = try launch()
        XCTAssertFalse(nextLaunch.isEnabled)
    }
}

extension XCTestCase {
    func isolatedPreferenceLauncher() -> () throws -> ClickThruPreferences {
        let suite = UUID().uuidString
        addTeardownBlock {
            try XCTUnwrap(UserDefaults(suiteName: suite)).removePersistentDomain(forName: suite)
        }
        return { ClickThruPreferences(defaults: try XCTUnwrap(UserDefaults(suiteName: suite))) }
    }
}
