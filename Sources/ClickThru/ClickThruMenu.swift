import AppKit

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
    private let startAtLogin = StartAtLoginMenuItem()
    private let openAccessibilitySettings: () -> Void

    init(openAccessibilitySettings: @escaping () -> Void) {
        self.openAccessibilitySettings = openAccessibilitySettings
        super.init()
        menu.addItem(permissionItem)
        menu.addItem(statusItem)
        instructionsItem.title = ClickThruConfiguration.accessInstructions
        menu.addItem(instructionsItem)
        menu.addItem(.separator())
        settingsItem.target = self
        menu.addItem(settingsItem)
        menu.addItem(startAtLogin.item)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(
            title: ClickThruConfiguration.quit,
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: ""
        )
        quitItem.target = NSApplication.shared
        menu.addItem(quitItem)
    }

    func update(hasAccessibilityAccess: Bool) {
        permissionItem.title =
            hasAccessibilityAccess
            ? ClickThruConfiguration.accessGranted
            : ClickThruConfiguration.accessRequired
        statusItem.title =
            hasAccessibilityAccess
            ? ClickThruConfiguration.clickThroughInactive
            : ClickThruConfiguration.accessExplanation
        instructionsItem.isHidden = hasAccessibilityAccess
    }

    @objc private func openSettings() {
        openAccessibilitySettings()
    }
}
