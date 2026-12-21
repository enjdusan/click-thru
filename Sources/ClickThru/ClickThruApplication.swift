import AppKit

@MainActor
final class ClickThruApplication: NSObject, NSApplicationDelegate {
    private let clickEventTap = ClickEventTap()
    private let preferences = ClickThruPreferences()
    private lazy var clickThruMenu = ClickThruMenu(
        openAccessibilitySettings: AccessibilityPermission.openSettings,
        toggleClickThrough: { [weak self] in self?.toggleEnabled() },
        frontmostApp: Self.frontmostApp,
        excludedApps: { [preferences] in preferences.excludedApps },
        setExcludedApp: { [weak self] identifier, name in self?.setExcludedApp(identifier: identifier, name: name) })
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        clickEventTap.excludedBundleIdentifiers = Set(preferences.excludedApps.keys)
        statusItem.menu = clickThruMenu.menu
        statusItem.button?.setAccessibilityLabel(ClickThruConfiguration.name)

        refreshPermission()
        let timer = Timer(
            timeInterval: ClickThruConfiguration.permissionRefreshInterval, target: self,
            selector: #selector(refreshPermission), userInfo: nil, repeats: true)
        permissionTimer = timer
        RunLoop.main.add(timer, forMode: .common)
        showFirstLaunchExplanation()
    }

    func applicationWillTerminate(_ notification: Notification) {
        permissionTimer?.invalidate()
        clickEventTap.stop()
        NSStatusBar.system.removeStatusItem(statusItem)
    }

    @objc private func refreshPermission() {
        let enabled = preferences.isEnabled
        let status = applyClickThrough(enabled: enabled)
        clickThruMenu.update(status: status, enabled: enabled)
        statusItem.button?.image = NSImage(systemSymbolName: status.symbol, accessibilityDescription: status.message)
        statusItem.button?.setAccessibilityValue(status.message)
        statusItem.button?.toolTip = status.message
    }

    private func applyClickThrough(enabled: Bool) -> ClickThruStatus {
        guard AccessibilityPermission.isGranted else {
            clickEventTap.stop()
            return .permissionRequired
        }
        guard enabled else {
            clickEventTap.stop()
            return .off
        }
        return clickEventTap.start() ? .running : .unavailable
    }

    private func toggleEnabled() {
        preferences.isEnabled.toggle()
        refreshPermission()
    }

    private static func frontmostApp() -> (identifier: String, name: String)? {
        guard let app = NSWorkspace.shared.frontmostApplication, app.activationPolicy == .regular,
            let identifier = app.bundleIdentifier
        else { return nil }
        return (identifier, app.localizedName ?? identifier)
    }

    private func setExcludedApp(identifier: String, name: String?) {
        var excludedApps = preferences.excludedApps
        excludedApps[identifier] = name
        preferences.excludedApps = excludedApps
        clickEventTap.excludedBundleIdentifiers = Set(excludedApps.keys)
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
        if alert.runModal() == .alertFirstButtonReturn { AccessibilityPermission.openSettings() }
    }
}
