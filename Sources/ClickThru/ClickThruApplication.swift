import AppKit

@MainActor
final class ClickThruApplication: NSObject, NSApplicationDelegate {
    private let clickThruMenu = ClickThruMenu(openAccessibilitySettings: AccessibilityPermission.openSettings)
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem.menu = clickThruMenu.menu
        statusItem.button?.setAccessibilityLabel(ClickThruConfiguration.name)

        refreshPermission()
        let timer = Timer(
            timeInterval: ClickThruConfiguration.permissionRefreshInterval,
            target: self,
            selector: #selector(refreshPermission),
            userInfo: nil,
            repeats: true
        )
        permissionTimer = timer
        RunLoop.main.add(timer, forMode: .common)
        showFirstLaunchExplanation()
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionTimer?.invalidate()
        NSStatusBar.system.removeStatusItem(statusItem)
    }

    @objc private func refreshPermission() {
        let hasAccessibilityAccess = AccessibilityPermission.isGranted
        clickThruMenu.update(hasAccessibilityAccess: hasAccessibilityAccess)

        let symbol = hasAccessibilityAccess ? ClickThruConfiguration.icon : ClickThruConfiguration.blockedIcon
        let state =
            hasAccessibilityAccess
            ? ClickThruConfiguration.clickThroughInactive
            : ClickThruConfiguration.accessRequired
        statusItem.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: state)
        statusItem.button?.setAccessibilityValue(state)
        statusItem.button?.toolTip = state
    }

    private func showFirstLaunchExplanation() {
        let preferences = UserDefaults.standard
        guard !preferences.bool(forKey: ClickThruConfiguration.explanationShownKey) else { return }
        preferences.set(true, forKey: ClickThruConfiguration.explanationShownKey)
        guard !AccessibilityPermission.isGranted else { return }

        let alert = NSAlert()
        alert.messageText = ClickThruConfiguration.accessExplanation
        alert.informativeText = ClickThruConfiguration.accessInstructions
        alert.addButton(withTitle: ClickThruConfiguration.openAccessibilitySettings)
        alert.addButton(withTitle: ClickThruConfiguration.notNow)
        NSApplication.shared.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            AccessibilityPermission.openSettings()
        }
    }
}
