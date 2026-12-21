import AppKit
import ApplicationServices

enum AccessibilityPermission {
    static var isGranted: Bool {
        AXIsProcessTrusted()
    }

    @MainActor
    static func openSettings() {
        guard let address = URL(string: ClickThruConfiguration.settingsAddress) else { return }
        NSWorkspace.shared.open(address)
    }
}
