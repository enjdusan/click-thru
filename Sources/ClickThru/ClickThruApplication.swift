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
        updateExclusions: { [weak self] change in self?.updateExclusions(change) })
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var permissionTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        syncExclusions()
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
        statusItem.button?.image = ClickThruMenu.statusImage(for: status)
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

    private static func frontmostApp() -> IdentifiedApp? {
        guard let app = NSWorkspace.shared.frontmostApplication, app.activationPolicy == .regular,
            let identifier = app.bundleIdentifier
        else { return nil }
        return IdentifiedApp(bundleIdentifier: identifier, name: app.localizedName ?? identifier)
    }

    private func updateExclusions(_ change: AppExclusionChange) {
        preferences.updateExclusions(change)
        syncExclusions()
    }

    private func syncExclusions() {
        clickEventTap.excludedBundleIdentifiers = Set(preferences.excludedApps.keys)
    }

    private func showFirstLaunchExplanation() {
        guard !preferences.hasHandledFirstLaunch else { return }
        preferences.hasHandledFirstLaunch = true
        guard !AccessibilityPermission.isGranted else { return }

        clickThruMenu.showAccessibilityExplanation()
    }
}
