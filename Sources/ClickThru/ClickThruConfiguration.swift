import CoreGraphics
import Foundation

enum ClickThruConfiguration {
    static let name = "ClickThru"
    static let accessRequired = "Accessibility access is required"
    static let accessGranted = "Accessibility access granted"
    static let enableClickThrough = "Enable ClickThru"
    static let clickThroughOn = "Click-through is on"
    static let clickThroughOff = "Click-through is off"
    static let clickThroughInactive = "Click-through is not running"
    static let accessExplanation = "ClickThru needs Accessibility access to focus the window you click."
    static let accessInstructions = "Add or turn on ClickThru in Accessibility settings."
    static let openAccessibilitySettings = "Open Accessibility Settings"
    static let settingsAddress = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    static let notNow = "Not Now"
    static let startAtLogin = "Start at Login"
    static let startAtLoginChangeFailed = "Could not change Start at Login."
    static let excludedApps = "Excluded Apps"
    static let excludeApp = "Exclude %@"
    static let removeExcludedApp = "Remove %@"
    static let noExcludedApps = "No Excluded Apps"
    static let quit = "Quit ClickThru"
    static let icon = "cursorarrow"
    static let blockedIcon = "cursorarrow.slash"
    static let blockedFallbackIcon = "pause.circle"
    static let enabledKey = "clickThroughEnabled"
    static let excludedAppsKey = "excludedApps"
    static let explanationShownKey = "accessibilityExplanationShown"
    static let normalWindowLayer = CGWindowLevelForKey(.normalWindow)
    static let popupMenuLayer = CGWindowLevelForKey(.popUpMenuWindow)
    static let menuBarLayers = [CGWindowLevelForKey(.mainMenuWindow), CGWindowLevelForKey(.statusWindow)]
    static let cursorLayer = CGWindowLevelForKey(.cursorWindow)
    static let focusQueueLabel = "click-thru.window-focus"
    static let focusBudget: TimeInterval = 0.2
    static let accessibilityCallBudget: TimeInterval = 0.035
    static let focusPollInterval: TimeInterval = 0.01
    static let firstClickCount: Int64 = 1
    static let clickModifiers: CGEventFlags = [
        .maskShift, .maskControl, .maskAlternate, .maskCommand, .maskSecondaryFn, .maskHelp,
    ]
    static let orderedMouseEvents: CGEventMask =
        (1 << CGEventType.leftMouseDown.rawValue)
        | (1 << CGEventType.leftMouseUp.rawValue)
        | (1 << CGEventType.leftMouseDragged.rawValue)
    static let permissionRefreshInterval: TimeInterval = 1
}
