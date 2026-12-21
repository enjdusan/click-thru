import AppKit

enum ClickThruStatus {
    case permissionRequired, off, unavailable, running

    var message: String {
        switch self {
        case .permissionRequired: ClickThruConfiguration.accessRequired
        case .off: ClickThruConfiguration.clickThroughOff
        case .unavailable: ClickThruConfiguration.clickThroughInactive
        case .running: ClickThruConfiguration.clickThroughOn
        }
    }

    var symbol: String { self == .running ? ClickThruConfiguration.icon : ClickThruConfiguration.blockedIcon }
}

@MainActor
final class ClickThruMenu: NSObject {
    let menu = NSMenu()
    private let permissionItem = NSMenuItem()
    private let statusItem = NSMenuItem()
    private let instructionsItem = NSMenuItem()
    private let settingsItem = NSMenuItem(
        title: ClickThruConfiguration.openAccessibilitySettings,
        action: #selector(openSettings),
        keyEquivalent: ""
    )
    private let enableItem = NSMenuItem(
        title: ClickThruConfiguration.enableClickThrough,
        action: #selector(toggleEnabled),
        keyEquivalent: ""
    )
    private let startAtLogin = StartAtLoginMenuItem()
    private let toggleClickThrough: () -> Void
    private let openAccessibilitySettings: () -> Void

    init(openAccessibilitySettings: @escaping () -> Void, toggleClickThrough: @escaping () -> Void) {
        self.toggleClickThrough = toggleClickThrough
        self.openAccessibilitySettings = openAccessibilitySettings
        super.init()
        menu.addItem(permissionItem)
        menu.addItem(statusItem)
        instructionsItem.title = ClickThruConfiguration.accessInstructions
        menu.addItem(instructionsItem)
        menu.addItem(.separator())
        enableItem.target = self
        menu.addItem(enableItem)
        settingsItem.target = self
        menu.addItem(settingsItem)
        menu.addItem(startAtLogin.item)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(
            title: ClickThruConfiguration.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        quitItem.target = NSApplication.shared
        menu.addItem(quitItem)
    }

    func update(status: ClickThruStatus, enabled: Bool) {
        let hasAccessibilityAccess = status != .permissionRequired
        enableItem.state = enabled ? .on : .off
        permissionItem.title =
            hasAccessibilityAccess ? ClickThruConfiguration.accessGranted : ClickThruConfiguration.accessRequired
        statusItem.title = hasAccessibilityAccess ? status.message : ClickThruConfiguration.accessExplanation
        instructionsItem.isHidden = hasAccessibilityAccess
    }

    @objc private func toggleEnabled() { toggleClickThrough() }

    @objc private func openSettings() { openAccessibilitySettings() }
}
