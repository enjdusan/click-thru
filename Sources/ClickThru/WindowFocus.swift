import AppKit
import ApplicationServices

enum WindowFocus {
    static func prepareClick(at point: CGPoint, deadline: DispatchTime, excludedBundleIdentifiers: Set<String>) {
        guard DispatchTime.now() < deadline, AccessibilityPermission.isGranted,
            let frontmostProcess = NSWorkspace.shared.frontmostApplication?.processIdentifier
        else { return }
        let ownProcess = ProcessInfo.processInfo.processIdentifier

        func target() -> ClickWindow? {
            guard DispatchTime.now() < deadline,
                AccessibilityPermission.isGranted,
                NSWorkspace.shared.frontmostApplication?.processIdentifier == frontmostProcess,
                let windows = onScreenWindows()
            else { return nil }
            return ClickPolicy.target(
                at: point, in: windows, frontmostProcess: frontmostProcess, ownProcess: ownProcess,
                focusedWindowBounds: {
                    focusedWindowBounds(in: AXUIElementCreateApplication(frontmostProcess), deadline: deadline)
                },
                excludedBundleIdentifiers: excludedBundleIdentifiers,
                bundleIdentifier: { processIdentifier in
                    NSRunningApplication(processIdentifier: processIdentifier)?.bundleIdentifier
                })
        }

        guard let destination = target() else { return }
        guard NSRunningApplication(processIdentifier: destination.processIdentifier)?.activationPolicy == .regular
        else { return }

        let application = AXUIElementCreateApplication(destination.processIdentifier)
        guard let windows = accessibilityWindows(in: application, deadline: deadline),
            let window = ClickPolicy.exactWindow(
                matching: destination.bounds, in: windows,
                hitWindow: hitWindow(at: point, processIdentifier: destination.processIdentifier, deadline: deadline),
                boundsOf: { frame(of: $0, deadline: deadline) },
                sameWindow: { CFEqual($0, $1) }),
            target() == destination
        else { return }

        let needsActivation = destination.processIdentifier != frontmostProcess
        if needsActivation {
            guard setTimeLimit(on: window, deadline: deadline) else { return }
            _ = AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
            guard setTimeLimit(on: application, deadline: deadline) else { return }
            let result = AXUIElementSetAttributeValue(application, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
            guard result == .success || result == .cannotComplete else { return }
        } else {
            requestFocus(on: window, deadline: deadline)
        }

        var canRefocusAfterActivation = needsActivation
        while setTimeLimit(on: application, deadline: deadline) {
            let status = focusStatus(of: window, in: application)
            if status.hasExactFocus { return }
            if status.isFrontmost, canRefocusAfterActivation {
                // Some apps restore their last focused window during activation.
                canRefocusAfterActivation = false
                requestFocus(on: window, deadline: deadline)
            }
            let remaining = remainingTime(until: deadline)
            guard remaining > 0 else { return }
            Thread.sleep(forTimeInterval: min(remaining, ClickThruConfiguration.focusPollInterval))
        }
    }

    private static func focusStatus(of window: AXUIElement, in application: AXUIElement)
        -> (isFrontmost: Bool, hasExactFocus: Bool)
    {
        var values: CFArray?
        let attributes = [kAXFrontmostAttribute, kAXFocusedWindowAttribute]
        guard AXUIElementCopyMultipleAttributeValues(application, attributes as CFArray, [], &values) == .success,
            let values = values as? [CFTypeRef], values.count == attributes.count, values.first as? Bool == true,
            let focusedWindow = values.last
        else { return (false, false) }

        return (true, CFGetTypeID(focusedWindow) == AXUIElementGetTypeID() && CFEqual(focusedWindow, window))
    }

    private static func requestFocus(on window: AXUIElement, deadline: DispatchTime) {
        guard setTimeLimit(on: window, deadline: deadline) else { return }
        _ = AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
        guard setTimeLimit(on: window, deadline: deadline) else { return }
        _ = AXUIElementSetAttributeValue(window, kAXFocusedAttribute as CFString, kCFBooleanTrue)
        guard setTimeLimit(on: window, deadline: deadline) else { return }
        _ = AXUIElementPerformAction(window, kAXRaiseAction as CFString)
    }

    private static func focusedWindowBounds(in application: AXUIElement, deadline: DispatchTime) -> CGRect? {
        var value: CFTypeRef?
        guard setTimeLimit(on: application, deadline: deadline),
            AXUIElementCopyAttributeValue(application, kAXFocusedWindowAttribute as CFString, &value) == .success,
            let value, CFGetTypeID(value) == AXUIElementGetTypeID()
        else { return nil }
        return frame(of: value as! AXUIElement, deadline: deadline)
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

    private static func accessibilityWindows(in application: AXUIElement, deadline: DispatchTime) -> [AXUIElement]? {
        var value: CFTypeRef?
        guard setTimeLimit(on: application, deadline: deadline),
            AXUIElementCopyAttributeValue(application, kAXWindowsAttribute as CFString, &value) == .success
        else { return nil }
        return value as? [AXUIElement]
    }

    private static func hitWindow(at point: CGPoint, processIdentifier: pid_t, deadline: DispatchTime) -> AXUIElement? {
        let system = AXUIElementCreateSystemWide()
        var hitElement: AXUIElement?
        var hitProcess: pid_t = 0
        var role: CFTypeRef?
        guard setTimeLimit(on: system, deadline: deadline),
            AXUIElementCopyElementAtPosition(system, Float(point.x), Float(point.y), &hitElement) == .success,
            let hitElement, AXUIElementGetPid(hitElement, &hitProcess) == .success, hitProcess == processIdentifier,
            setTimeLimit(on: hitElement, deadline: deadline),
            AXUIElementCopyAttributeValue(hitElement, kAXRoleAttribute as CFString, &role) == .success,
            let role = role as? String
        else { return nil }

        if role == kAXWindowRole { return hitElement }

        var containingWindow: CFTypeRef?
        guard setTimeLimit(on: hitElement, deadline: deadline),
            AXUIElementCopyAttributeValue(hitElement, kAXWindowAttribute as CFString, &containingWindow) == .success,
            let containingWindow, CFGetTypeID(containingWindow) == AXUIElementGetTypeID()
        else { return nil }
        return (containingWindow as! AXUIElement)
    }

    private static func frame(of window: AXUIElement, deadline: DispatchTime) -> CGRect? {
        var values: CFArray?
        let attributes = [kAXPositionAttribute, kAXSizeAttribute]
        guard setTimeLimit(on: window, deadline: deadline),
            AXUIElementCopyMultipleAttributeValues(window, attributes as CFArray, [], &values) == .success,
            let geometry = values as? [CFTypeRef], geometry.count == attributes.count,
            let positionValue = geometry.first, CFGetTypeID(positionValue) == AXValueGetTypeID(),
            let sizeValue = geometry.last, CFGetTypeID(sizeValue) == AXValueGetTypeID()
        else { return nil }

        var position = CGPoint.zero
        var size = CGSize.zero
        guard AXValueGetValue(positionValue as! AXValue, .cgPoint, &position),
            AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)
        else { return nil }
        return CGRect(origin: position, size: size)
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
