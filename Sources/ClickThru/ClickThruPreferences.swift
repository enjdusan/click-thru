import Foundation

struct ClickThruPreferences {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [ClickThruConfiguration.enabledKey: true])
    }

    var isEnabled: Bool {
        get { defaults.bool(forKey: ClickThruConfiguration.enabledKey) }
        nonmutating set { defaults.set(newValue, forKey: ClickThruConfiguration.enabledKey) }
    }
}
