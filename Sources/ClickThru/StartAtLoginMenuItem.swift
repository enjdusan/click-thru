import AppKit
import OSLog

@MainActor
final class StartAtLoginMenuItem: NSObject, NSMenuItemValidation {
    let item = NSMenuItem(
        title: ClickThruConfiguration.startAtLogin,
        action: #selector(toggle),
        keyEquivalent: ""
    )
    private let isEnabled: () -> Bool
    private let setEnabled: (Bool) throws -> Void

    init(
        isEnabled: @escaping () -> Bool = StartAtLogin.isEnabled,
        setEnabled: @escaping (Bool) throws -> Void = StartAtLogin.setEnabled
    ) {
        self.isEnabled = isEnabled
        self.setEnabled = setEnabled
        super.init()
        item.target = self
        refreshState()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        refreshState()
        return true
    }

    @objc private func toggle() {
        do {
            try setEnabled(!isEnabled())
        } catch {
            Logger().error("\(ClickThruConfiguration.startAtLoginChangeFailed) \(error.localizedDescription)")
        }
        refreshState()
    }

    private func refreshState() {
        item.state = isEnabled() ? .on : .off
    }
}
