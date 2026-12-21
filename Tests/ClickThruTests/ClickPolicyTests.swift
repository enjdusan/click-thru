import CoreGraphics
import XCTest

@testable import ClickThru

final class ClickPolicyTests: XCTestCase {
    private let editor = ClickWindow(
        number: 10, processIdentifier: 100, layer: ClickThruConfiguration.normalWindowLayer,
        bounds: CGRect(x: 0, y: 30, width: 400, height: 600), opacity: 1)
    private let browser = ClickWindow(
        number: 20, processIdentifier: 200, layer: ClickThruConfiguration.normalWindowLayer,
        bounds: CGRect(x: 400, y: 30, width: 400, height: 600), opacity: 1)
    private let browserButton = CGPoint(x: 500, y: 300)

    func testPlainClickChoosesTheVisibleBrowserWindow() { XCTAssertEqual(pick(), browser) }

    func testClickIntoAnExcludedAppPassesThroughUntilRemoved() {
        var excludedProcesses = Set([browser.processIdentifier])
        XCTAssertNil(pick(excludedProcesses: excludedProcesses))

        excludedProcesses.remove(browser.processIdentifier)
        XCTAssertEqual(pick(excludedProcesses: excludedProcesses), browser)
    }

    func testClickFromAnExcludedAppCanChooseAnAllowedDestination() {
        XCTAssertEqual(pick(excludedProcesses: [editor.processIdentifier]), browser)
    }

    func testPlainClickIntoTheActiveWindowPassesThrough() { XCTAssertNil(pick(frontmost: browser.processIdentifier)) }

    func testDisabledOrUntrustedClickThroughPassesThrough() {
        XCTAssertNil(pick(enabled: false))
        XCTAssertNil(pick(trusted: false))
    }

    func testModifiedPressAndOtherButtonsPassThrough() { XCTAssertNil(pick(isPlainPress: false)) }

    func testClickOutsideAnOpenMenuPassesThrough() {
        let menu = ClickWindow(
            number: 30, processIdentifier: 100, layer: ClickThruConfiguration.popupMenuLayer,
            bounds: CGRect(x: 0, y: 30, width: 100, height: 150), opacity: 1)
        XCTAssertNil(pick(windows: [menu, editor, browser]))
    }

    func testClickThroughLeavesTheMenuBarAndOverlaysAlone() {
        let layers =
            ClickThruConfiguration.menuBarLayers + [
                CGWindowLevelForKey(.dockWindow), CGWindowLevelForKey(.floatingWindow),
            ]
        for layer in layers {
            let surface = ClickWindow(
                number: 30, processIdentifier: 400, layer: layer, bounds: browser.bounds, opacity: 1)
            XCTAssertNil(pick(windows: [surface, editor, browser]))
        }
    }

    func testSecondVisibleWindowFromTheSameAppMakesTheTargetUncertain() {
        let otherWindow = ClickWindow(
            number: 30, processIdentifier: browser.processIdentifier, layer: browser.layer,
            bounds: CGRect(x: 400, y: 650, width: 400, height: 300), opacity: 1)
        XCTAssertNil(pick(windows: [editor, browser, otherWindow]))
    }

    func testUnknownTargetPassesThrough() {
        XCTAssertNil(pick(point: .zero))
        XCTAssertNil(pick(frontmost: nil))
    }

    private func pick(
        point: CGPoint? = nil, windows: [ClickWindow]? = nil, frontmost: pid_t? = 100, enabled: Bool = true,
        trusted: Bool = true, isPlainPress: Bool = true, excludedProcesses: Set<pid_t> = []
    ) -> ClickWindow? {
        ClickPolicy.target(
            at: point ?? browserButton, in: windows ?? [editor, browser], frontmostProcess: frontmost, ownProcess: 300,
            enabled: enabled, trusted: trusted, isPlainPress: isPlainPress,
            isExcludedDestination: { excludedProcesses.contains($0) })
    }
}
