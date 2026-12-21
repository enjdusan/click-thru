import CoreGraphics

struct ClickWindow: Equatable {
    let number: CGWindowID
    let processIdentifier: pid_t
    let layer: Int32
    let bounds: CGRect
    let opacity: Double

    var isVisible: Bool { opacity > 0 && !bounds.isEmpty }
}

struct ClickTarget {
    let window: ClickWindow
    let activationMayCoverClick: Bool

    func allowsActivation(windowPreselected: Bool) -> Bool {
        windowPreselected || !activationMayCoverClick
    }
}

enum ClickPolicy {
    static func acceptsPress(type: CGEventType, event: CGEvent, enabled: Bool, trusted: @autoclosure () -> Bool) -> Bool {
        enabled && type == .leftMouseDown
            && event.flags.intersection(ClickThruConfiguration.clickModifiers).isEmpty
            && event.getIntegerValueField(.mouseEventClickState) == ClickThruConfiguration.firstClickCount
            && trusted()
    }

    static func target(
        at point: CGPoint, in windows: [ClickWindow], frontmostProcess: pid_t?, ownProcess: pid_t,
        focusedWindowBounds: () -> CGRect? = { nil },
        excludedBundleIdentifiers: Set<String>, bundleIdentifier: (pid_t) -> String?
    ) -> ClickTarget? {
        guard let frontmostProcess else { return nil }

        let visibleWindows = windows.filter(\.isVisible)
        guard
            !visibleWindows.contains(where: {
                $0.layer == ClickThruConfiguration.popupMenuLayer
                    || (ClickThruConfiguration.menuBarLayers.contains($0.layer) && $0.bounds.contains(point))
            })
        else { return nil }

        guard
            let target = visibleWindows.first(where: {
                $0.layer != ClickThruConfiguration.cursorLayer && $0.bounds.contains(point)
            }), target.layer == ClickThruConfiguration.normalWindowLayer, target.processIdentifier != ownProcess
        else { return nil }

        guard
            !visibleWindows.contains(where: {
                $0.number != target.number && $0.processIdentifier == target.processIdentifier
                    && $0.layer == target.layer && $0.bounds == target.bounds
            })
        else { return nil }

        guard excludedBundleIdentifiers.isEmpty
            || bundleIdentifier(target.processIdentifier).map({ !excludedBundleIdentifiers.contains($0) }) == true
        else { return nil }

        guard target.processIdentifier != frontmostProcess || focusedWindowBounds().map({ $0 != target.bounds }) == true
        else { return nil }

        let activationMayCoverClick = visibleWindows.contains {
            $0.processIdentifier == target.processIdentifier && $0.number != target.number
                && $0.layer != ClickThruConfiguration.cursorLayer && $0.bounds.contains(point)
        }
        return ClickTarget(window: target, activationMayCoverClick: activationMayCoverClick)
    }
}
