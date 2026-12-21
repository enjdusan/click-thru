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
final class ClickThruMenu: NSObject, NSMenuDelegate {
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
    private let exclusionsMenu = NSMenu()
    private let toggleClickThrough: () -> Void
    private let openAccessibilitySettings: () -> Void
    private let frontmostApp: () -> IdentifiedApp?
    private let excludedApps: () -> [String: String]
    private let updateExclusions: (AppExclusionChange) -> Void

    init(
        openAccessibilitySettings: @escaping () -> Void, toggleClickThrough: @escaping () -> Void,
        frontmostApp: @escaping () -> IdentifiedApp?,
        excludedApps: @escaping () -> [String: String],
        updateExclusions: @escaping (AppExclusionChange) -> Void
    ) {
        self.toggleClickThrough = toggleClickThrough
        self.openAccessibilitySettings = openAccessibilitySettings
        self.frontmostApp = frontmostApp
        self.excludedApps = excludedApps
        self.updateExclusions = updateExclusions
        super.init()
        menu.delegate = self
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
        let exclusionsItem = NSMenuItem(title: ClickThruConfiguration.excludedApps, action: nil, keyEquivalent: "")
        exclusionsItem.submenu = exclusionsMenu
        menu.addItem(exclusionsItem)
        menu.addItem(.separator())
        let quitItem = NSMenuItem(
            title: ClickThruConfiguration.quit, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
        quitItem.target = NSApplication.shared
        menu.addItem(quitItem)
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        let currentApp = frontmostApp()
        let exclusions = excludedApps()
        exclusionsMenu.removeAllItems()
        if let currentApp, exclusions[currentApp.bundleIdentifier] == nil {
            addExclusionItem(
                String(format: ClickThruConfiguration.excludeApp, currentApp.name),
                change: .add(currentApp))
        }
        if exclusionsMenu.numberOfItems > 0, !exclusions.isEmpty { exclusionsMenu.addItem(.separator()) }

        let sortedExclusions = exclusions.sorted { $0.value.localizedStandardCompare($1.value) == .orderedAscending }
        for (bundleIdentifier, name) in sortedExclusions {
            addExclusionItem(
                String(format: ClickThruConfiguration.removeExcludedApp, name),
                change: .remove(bundleIdentifier: bundleIdentifier))
        }
        guard exclusionsMenu.numberOfItems == 0 else { return }
        exclusionsMenu.addItem(withTitle: ClickThruConfiguration.noExcludedApps, action: nil, keyEquivalent: "")
    }

    private func addExclusionItem(_ title: String, change: AppExclusionChange) {
        let item = NSMenuItem(title: title, action: #selector(changeExclusion), keyEquivalent: "")
        item.target = self
        item.representedObject = change
        exclusionsMenu.addItem(item)
    }

    @objc private func changeExclusion(_ item: NSMenuItem) {
        guard let change = item.representedObject as? AppExclusionChange else { return }
        updateExclusions(change)
    }

    func update(status: ClickThruStatus, enabled: Bool) {
        let hasAccessibilityAccess = status != .permissionRequired
        enableItem.state = enabled ? .on : .off
        permissionItem.title =
            hasAccessibilityAccess ? ClickThruConfiguration.accessGranted : ClickThruConfiguration.accessRequired
        statusItem.title = hasAccessibilityAccess ? status.message : ClickThruConfiguration.accessExplanation
        instructionsItem.isHidden = hasAccessibilityAccess
    }

    func updateStatusButton(_ button: NSStatusBarButton?, status: ClickThruStatus) {
        guard let button else { return }
        button.image = Self.statusImage(for: status)
        button.setAccessibilityValue(status.message)
        button.toolTip = status.message
    }

    func showAccessibilityExplanation() {
        let alert = NSAlert()
        alert.messageText = ClickThruConfiguration.accessExplanation
        alert.informativeText = ClickThruConfiguration.accessInstructions
        alert.addButton(withTitle: ClickThruConfiguration.openAccessibilitySettings)
        alert.addButton(withTitle: ClickThruConfiguration.notNow)
        NSApplication.shared.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn { openAccessibilitySettings() }
    }

    static func statusImage(
        for status: ClickThruStatus,
        loadSymbol: (String, String?) -> NSImage? = NSImage.init(systemSymbolName:accessibilityDescription:)
    ) -> NSImage? {
        let image = loadSymbol(status.symbol, status.message)
        guard status != .running else { return image }
        return image ?? loadSymbol(ClickThruConfiguration.blockedFallbackIcon, status.message)
    }

    @objc private func toggleEnabled() { toggleClickThrough() }

    @objc private func openSettings() { openAccessibilitySettings() }
}
