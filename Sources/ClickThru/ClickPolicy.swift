import CoreGraphics

struct ClickWindow: Equatable {
    let number: CGWindowID
    let processIdentifier: pid_t
    let layer: Int32
    let bounds: CGRect
    let opacity: Double

    var isVisible: Bool { opacity > 0 && !bounds.isEmpty }
}

enum ClickPolicy {
    static func target(
        at point: CGPoint, in windows: [ClickWindow], frontmostProcess: pid_t?, ownProcess: pid_t, enabled: Bool,
        trusted: Bool, isPlainPress: Bool, focusedWindowBounds: () -> CGRect? = { nil },
        isExcludedDestination: (pid_t) -> Bool
    ) -> ClickWindow? {
        guard enabled, trusted, isPlainPress, let frontmostProcess else { return nil }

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

        guard !isExcludedDestination(target.processIdentifier) else { return nil }
        if target.processIdentifier == frontmostProcess {
            guard let bounds = focusedWindowBounds(), bounds != target.bounds else { return nil }
        }
        return target
    }
}
