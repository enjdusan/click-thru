import AppKit

@main
struct ClickThru {
    @MainActor
    static func main() {
        let application = NSApplication.shared
        let delegate = ClickThruApplication()
        application.delegate = delegate
        withExtendedLifetime(delegate) {
            application.run()
        }
    }
}
