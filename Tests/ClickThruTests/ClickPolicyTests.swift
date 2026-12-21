import CoreGraphics
import XCTest

@testable import ClickThru

private enum TestProcess {
    static let editor: pid_t = 100
    static let browser: pid_t = 200
    static let clickThru: pid_t = 300
    static let system: pid_t = 400
}

private let editorIdentifier = TestApps.editor.bundleIdentifier
private let browserIdentifier = TestApps.browser.bundleIdentifier

final class ClickPolicyTests: XCTestCase {
    private let editor = ClickWindow(
        number: 10, processIdentifier: TestProcess.editor, layer: ClickThruConfiguration.normalWindowLayer,
        bounds: CGRect(x: 0, y: 30, width: 400, height: 600), opacity: 1)
    private let browser = ClickWindow(
        number: 20, processIdentifier: TestProcess.browser, layer: ClickThruConfiguration.normalWindowLayer,
        bounds: CGRect(x: 400, y: 30, width: 400, height: 600), opacity: 1)
    private let browserButton = CGPoint(x: 500, y: 300)
    private let otherBrowserWindow = ClickWindow(
        number: 30, processIdentifier: TestProcess.browser, layer: ClickThruConfiguration.normalWindowLayer,
        bounds: CGRect(x: 400, y: 650, width: 400, height: 300), opacity: 1)

    func testPlainClickChoosesTheVisibleBrowserWindow() { XCTAssertEqual(pick(), browser) }

    func testClickIntoAnExcludedAppPassesThroughUntilRemoved() {
        let windows = [editor, browser, otherBrowserWindow]
        let otherBrowserButton = CGPoint(x: otherBrowserWindow.bounds.midX, y: otherBrowserWindow.bounds.midY)
        var excludedApps = Set([browserIdentifier])
        XCTAssertNil(pick(windows: windows, excludedApps: excludedApps))
        XCTAssertNil(pick(point: otherBrowserButton, windows: windows, excludedApps: excludedApps))

        excludedApps.remove(browserIdentifier)
        XCTAssertEqual(pick(windows: windows, excludedApps: excludedApps), browser)
        XCTAssertEqual(
            pick(point: otherBrowserButton, windows: windows, excludedApps: excludedApps), otherBrowserWindow)
    }

    func testClickFromAnExcludedAppCanChooseAnAllowedDestination() {
        XCTAssertEqual(pick(excludedApps: [editorIdentifier]), browser)
    }

    func testUnknownDestinationAppPassesThroughWhenExclusionsApply() {
        XCTAssertNil(pick(excludedApps: [editorIdentifier], bundleIdentifiers: [:]))
        XCTAssertEqual(pick(bundleIdentifiers: [:]), browser)
    }

    func testPlainClickIntoTheActiveWindowPassesThrough() {
        XCTAssertNil(
            pick(
                windows: [browser, otherBrowserWindow, editor], frontmost: browser.processIdentifier,
                focusedWindowBounds: browser.bounds))
    }

    func testDisabledOrUntrustedClickThroughPassesThrough() {
        XCTAssertNil(pick(enabled: false))
        XCTAssertNil(pick(trusted: false))
    }

    func testModifiedPressAndOtherButtonsPassThrough() throws {
        let modifiers: [CGEventFlags] = [.maskShift, .maskControl, .maskAlternate, .maskCommand, .maskSecondaryFn, .maskHelp]
        for flags in modifiers {
            XCTAssertNil(pick(event: try press(flags: flags)))
        }
        let otherEvents: [CGEventType] = [.rightMouseDown, .otherMouseDown, .leftMouseDragged, .leftMouseUp]
        for type in otherEvents {
            XCTAssertNil(pick(event: try press(type: type)))
        }
    }

    func testSecondClickPassesThrough() throws {
        XCTAssertNil(pick(event: try press(clickCount: 2)))
    }

    func testCapsLockStillAllowsAnUnmodifiedClick() throws {
        XCTAssertEqual(pick(event: try press(flags: .maskAlphaShift)), browser)
    }

    func testClickOutsideAnOpenMenuPassesThrough() {
        let menu = ClickWindow(
            number: 30, processIdentifier: TestProcess.editor, layer: ClickThruConfiguration.popupMenuLayer,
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
                number: 30, processIdentifier: TestProcess.system, layer: layer, bounds: browser.bounds, opacity: 1)
            XCTAssertNil(pick(windows: [surface, editor, browser]))
        }
    }

    func testClickChoosesAnExactWindowOfTheInactiveApp() {
        XCTAssertEqual(pick(windows: [editor, otherBrowserWindow, browser]), browser)
    }

    func testClickChoosesAnotherWindowOfTheActiveApp() {
        XCTAssertEqual(
            pick(
                windows: [browser, otherBrowserWindow, editor], frontmost: browser.processIdentifier,
                focusedWindowBounds: otherBrowserWindow.bounds),
            browser)
    }

    func testClickChoosesTheVisibleWindowWhereTwoWindowsOverlap() {
        let upperBrowserWindow = ClickWindow(
            number: 31, processIdentifier: browser.processIdentifier, layer: browser.layer,
            bounds: CGRect(x: 650, y: 30, width: 400, height: 600), opacity: 1)
        let windows = [editor, upperBrowserWindow, browser]

        let overlapPoint = CGPoint(x: 700, y: 300)
        XCTAssertEqual(
            pick(
                point: overlapPoint, windows: windows, frontmost: browser.processIdentifier,
                focusedWindowBounds: browser.bounds), upperBrowserWindow)
        XCTAssertEqual(pick(point: browserButton, windows: windows), browser)
    }

    func testInactiveAppCanRestoreAnotherWindowOverTheClick() {
        let overlappingWindow = ClickWindow(
            number: 31, processIdentifier: browser.processIdentifier, layer: browser.layer,
            bounds: CGRect(x: 450, y: 30, width: 400, height: 600), opacity: 1)

        XCTAssertNil(pick(windows: [editor, browser, overlappingWindow]))
    }

    func testIndistinguishableWindowsOfTheSameAppPassThrough() {
        let equalSizedBrowserWindow = ClickWindow(
            number: 31, processIdentifier: browser.processIdentifier, layer: browser.layer,
            bounds: browser.bounds, opacity: browser.opacity)

        XCTAssertNil(pick(windows: [browser, equalSizedBrowserWindow, editor]))
    }

    func testExactWindowRequiresTheAccessibilityHitToAgreeWithTheUniqueMatch() {
        let windows = [browser, otherBrowserWindow]
        func select(hitWindow: ClickWindow?, windows: [ClickWindow]) -> ClickWindow? {
            ClickPolicy.exactWindow(
                matching: browser.bounds, in: windows, hitWindow: hitWindow,
                boundsOf: { $0.bounds }, sameWindow: { $0.number == $1.number })
        }

        XCTAssertNil(select(hitWindow: otherBrowserWindow, windows: windows))
        XCTAssertNil(select(hitWindow: nil, windows: windows))
        XCTAssertNil(select(hitWindow: browser, windows: [browser, browser]))
        XCTAssertEqual(select(hitWindow: browser, windows: windows), browser)
    }

    func testUnknownTargetPassesThrough() {
        XCTAssertNil(pick(point: .zero))
        XCTAssertNil(pick(frontmost: nil))
        XCTAssertNil(
            pick(windows: [browser, otherBrowserWindow, editor], frontmost: browser.processIdentifier))
    }

    private func pick(
        point: CGPoint? = nil, windows: [ClickWindow]? = nil, frontmost: pid_t? = TestProcess.editor, enabled: Bool = true,
        trusted: Bool = true, event: CGEvent? = nil, focusedWindowBounds: CGRect? = nil,
        excludedApps: Set<String> = [],
        bundleIdentifiers: [pid_t: String] = [TestProcess.editor: editorIdentifier, TestProcess.browser: browserIdentifier]
    ) -> ClickWindow? {
        guard let event = event ?? (try? press()),
            ClickPolicy.acceptsPress(type: event.type, event: event, enabled: enabled, trusted: trusted)
        else { return nil }
        return ClickPolicy.target(
            at: point ?? browserButton, in: windows ?? [editor, browser], frontmostProcess: frontmost,
            ownProcess: TestProcess.clickThru,
            focusedWindowBounds: { focusedWindowBounds },
            excludedBundleIdentifiers: excludedApps, bundleIdentifier: { bundleIdentifiers[$0] }
        )
    }

    private func press(type: CGEventType = .leftMouseDown, flags: CGEventFlags = [], clickCount: Int64 = 1) throws
        -> CGEvent
    {
        let event = try XCTUnwrap(CGEvent(source: nil))
        event.type = type
        event.flags = flags
        event.setIntegerValueField(.mouseEventClickState, value: clickCount)
        return event
    }
}
