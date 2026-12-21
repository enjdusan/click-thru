import AppKit
import ApplicationServices

enum WindowFocus {
    static func prepareClick(at point: CGPoint, deadline: DispatchTime, excludedBundleIdentifiers: Set<String>) {
        guard DispatchTime.now() < deadline, AccessibilityPermission.isGranted else { return }
        let frontmostProcess = NSWorkspace.shared.frontmostApplication?.processIdentifier
        let ownProcess = ProcessInfo.processInfo.processIdentifier
        func target() -> ClickWindow? {
            guard DispatchTime.now() < deadline, let windows = onScreenWindows() else { return nil }
            return ClickPolicy.target(
                at: point, in: windows, frontmostProcess: frontmostProcess, ownProcess: ownProcess, enabled: true,
                trusted: AccessibilityPermission.isGranted, isPlainPress: true
            ) { processIdentifier in
                guard !excludedBundleIdentifiers.isEmpty,
                    let identifier = NSRunningApplication(processIdentifier: processIdentifier)?.bundleIdentifier
                else { return false }
                return excludedBundleIdentifiers.contains(identifier)
            }
        }

        guard let destination = target(),
            NSRunningApplication(processIdentifier: destination.processIdentifier)?.activationPolicy == .regular
        else { return }

        let system = AXUIElementCreateSystemWide()
        var hitElement: AXUIElement?
        var hitProcess: pid_t = 0
        guard setTimeLimit(on: system, deadline: deadline),
            AXUIElementCopyElementAtPosition(system, Float(point.x), Float(point.y), &hitElement) == .success,
            let hitElement, AXUIElementGetPid(hitElement, &hitProcess) == .success,
            hitProcess == destination.processIdentifier
        else { return }

        let application = AXUIElementCreateApplication(destination.processIdentifier)
        guard let window = exactWindow(in: application, matching: destination.bounds, deadline: deadline),
            target() == destination, setTimeLimit(on: window, deadline: deadline)
        else { return }

        _ = AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
        guard setTimeLimit(on: application, deadline: deadline) else { return }
        let result = AXUIElementSetAttributeValue(application, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        guard result == .success || result == .cannotComplete else { return }

        while setTimeLimit(on: application, deadline: deadline) {
            var values: CFArray?
            let attributes = [kAXFrontmostAttribute, kAXFocusedWindowAttribute] as CFArray
            if AXUIElementCopyMultipleAttributeValues(application, attributes, [], &values) == .success,
                let values = values as? [Any], values.count == 2, values[0] as? Bool == true,
                CFEqual(values[1] as CFTypeRef, window)
            {
                return
            }
            let remaining = remainingTime(until: deadline)
            guard remaining > 0 else { return }
            Thread.sleep(forTimeInterval: min(remaining, ClickThruConfiguration.focusPollInterval))
        }
    }

    private static func onScreenWindows() -> [ClickWindow]? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let rows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else { return nil }
        var windows: [ClickWindow] = []
        for row in rows {
            guard let number = row[kCGWindowNumber as String] as? CGWindowID,
                let process = row[kCGWindowOwnerPID as String] as? pid_t,
                let layer = row[kCGWindowLayer as String] as? Int32,
                let dictionary = row[kCGWindowBounds as String] as? NSDictionary,
                let bounds = CGRect(dictionaryRepresentation: dictionary as CFDictionary),
                let opacity = row[kCGWindowAlpha as String] as? Double
            else { return nil }

            windows.append(
                ClickWindow(number: number, processIdentifier: process, layer: layer, bounds: bounds, opacity: opacity))
        }
        return windows
    }

    private static func exactWindow(in application: AXUIElement, matching bounds: CGRect, deadline: DispatchTime)
        -> AXUIElement?
    {
        var value: CFTypeRef?
        guard setTimeLimit(on: application, deadline: deadline),
            AXUIElementCopyAttributeValue(application, kAXWindowsAttribute as CFString, &value) == .success,
            let windows = value as? [AXUIElement]
        else { return nil }

        var match: AXUIElement?
        for window in windows {
            var values: CFArray?
            let attributes = [kAXPositionAttribute, kAXSizeAttribute] as CFArray
            guard setTimeLimit(on: window, deadline: deadline),
                AXUIElementCopyMultipleAttributeValues(window, attributes, [], &values) == .success,
                let geometry = values as? [CFTypeRef], geometry.count == 2,
                geometry.allSatisfy({ CFGetTypeID($0) == AXValueGetTypeID() })
            else { return nil }

            var position = CGPoint.zero
            var size = CGSize.zero
            guard AXValueGetValue(geometry[0] as! AXValue, .cgPoint, &position),
                AXValueGetValue(geometry[1] as! AXValue, .cgSize, &size)
            else { return nil }

            guard CGRect(origin: position, size: size) == bounds else { continue }
            guard match == nil else { return nil }
            match = window
        }
        return match
    }

    private static func setTimeLimit(on element: AXUIElement, deadline: DispatchTime) -> Bool {
        let timeout = min(remainingTime(until: deadline), ClickThruConfiguration.accessibilityCallBudget)
        return timeout > 0 && AXUIElementSetMessagingTimeout(element, Float(timeout)) == .success
    }

    private static func remainingTime(until deadline: DispatchTime) -> TimeInterval {
        let now = DispatchTime.now().uptimeNanoseconds
        guard deadline.uptimeNanoseconds > now else { return 0 }
        return Double(deadline.uptimeNanoseconds - now) / Double(NSEC_PER_SEC)
    }
}
