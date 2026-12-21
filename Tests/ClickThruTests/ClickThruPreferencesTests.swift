import Foundation
import XCTest

@testable import ClickThru

final class ClickThruPreferencesTests: XCTestCase {
    func testAppExclusionsStartEmptyAndRememberChangesAcrossLaunches() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let browserIdentifier = "example.browser"
        let browserName = "Browser"
        let preferences = ClickThruPreferences(defaults: defaults)
        XCTAssertTrue(preferences.excludedApps.isEmpty)
        preferences.isEnabled = false
        preferences.excludedApps[browserIdentifier] = browserName

        let nextLaunch = ClickThruPreferences(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
        XCTAssertEqual(nextLaunch.excludedApps, [browserIdentifier: browserName])
        XCTAssertFalse(nextLaunch.isEnabled)
        nextLaunch.excludedApps.removeValue(forKey: browserIdentifier)

        let finalLaunch = ClickThruPreferences(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
        XCTAssertTrue(finalLaunch.excludedApps.isEmpty)
        XCTAssertFalse(finalLaunch.isEnabled)
    }

    func testClickThroughStartsOnAndRemembersWhenTurnedOff() throws {
        let suite = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let preferences = ClickThruPreferences(defaults: defaults)
        XCTAssertTrue(preferences.isEnabled)
        preferences.isEnabled = false

        let nextLaunch = ClickThruPreferences(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
        XCTAssertFalse(nextLaunch.isEnabled)
    }
}
