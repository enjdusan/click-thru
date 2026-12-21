import Foundation

struct IdentifiedApp {
    let bundleIdentifier: String
    let name: String
}

enum AppExclusionChange {
    case add(IdentifiedApp)
    case remove(bundleIdentifier: String)
}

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

    var hasHandledFirstLaunch: Bool {
        get { defaults.bool(forKey: ClickThruConfiguration.explanationShownKey) }
        nonmutating set { defaults.set(newValue, forKey: ClickThruConfiguration.explanationShownKey) }
    }

    private(set) var excludedApps: [String: String] {
        get { defaults.dictionary(forKey: ClickThruConfiguration.excludedAppsKey) as? [String: String] ?? [:] }
        nonmutating set { defaults.set(newValue, forKey: ClickThruConfiguration.excludedAppsKey) }
    }

    func updateExclusions(_ change: AppExclusionChange) {
        var exclusions = excludedApps
        switch change {
        case .add(let app):
            exclusions[app.bundleIdentifier] = app.name
        case .remove(let bundleIdentifier):
            exclusions.removeValue(forKey: bundleIdentifier)
        }
        excludedApps = exclusions
    }
}
