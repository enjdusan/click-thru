import Foundation
import XCTest

@testable import ClickThru

final class ClickThruPreferencesTests: XCTestCase {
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
