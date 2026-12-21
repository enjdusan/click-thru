@testable import ClickThru

enum TestApps {
    static let editor = IdentifiedApp(bundleIdentifier: "example.editor", name: "Editor")
    static let browser = IdentifiedApp(bundleIdentifier: "example.browser", name: "Browser")
}

enum TestMenuTitles {
    static let excludedApps = "Excluded Apps"
    static let excludeBrowser = "Exclude Browser"
    static let excludeEditor = "Exclude Editor"
    static let removeBrowser = "Remove Browser"
    static let accessRequired = "Accessibility access is required"
    static let accessGranted = "Accessibility access granted"
    static let clickThroughOff = "Click-through is off"
    static let clickThroughOn = "Click-through is on"
    static let accessInstructions = "Add or turn on ClickThru in Accessibility settings."
    static let openAccessibilitySettings = "Open Accessibility Settings"
    static let startAtLogin = "Start at Login"
    static let enableClickThrough = "Enable ClickThru"
    static let quit = "Quit ClickThru"
}

enum TestMenuIcons {
    static let slashedPointer = "cursorarrow.slash"
}
