import Foundation

enum ClickThruConfiguration {
    static let name = "ClickThru"
    static let accessRequired = "Accessibility access is required"
    static let accessGranted = "Accessibility access granted"
    static let clickThroughInactive = "Click-through is not running"
    static let accessExplanation = "ClickThru needs Accessibility access to focus the window you click."
    static let accessInstructions = "Add or turn on ClickThru in Accessibility settings."
    static let openAccessibilitySettings = "Open Accessibility Settings"
    static let settingsAddress = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    static let notNow = "Not Now"
    static let startAtLogin = "Start at Login"
    static let startAtLoginChangeFailed = "Could not change Start at Login."
    static let quit = "Quit ClickThru"
    static let icon = "cursorarrow"
    static let blockedIcon = "cursorarrow.slash"
    static let explanationShownKey = "accessibilityExplanationShown"
    static let permissionRefreshInterval: TimeInterval = 1
}
