import CoreGraphics
import Foundation

final class ClickEventTap {
    var excludedBundleIdentifiers: Set<String> = []
    private let focusQueue = DispatchQueue(label: ClickThruConfiguration.focusQueueLabel, qos: .userInteractive)
    private let focusAvailable = DispatchSemaphore(value: 1)
    private var port: CFMachPort?
    private var source: CFRunLoopSource?

    func start() -> Bool {
        if let port {
            CGEvent.tapEnable(tap: port, enable: true)
            if CGEvent.tapIsEnabled(tap: port) { return true }
            stop()
        }

        guard
            let port = CGEvent.tapCreate(
                tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                eventsOfInterest: ClickThruConfiguration.orderedMouseEvents, callback: clickEventCallback,
                userInfo: Unmanaged.passUnretained(self).toOpaque()),
            let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        else { return false }

        CGEvent.tapEnable(tap: port, enable: true)
        guard CGEvent.tapIsEnabled(tap: port) else {
            CFMachPortInvalidate(port)
            return false
        }
        self.port = port
        self.source = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        return true
    }

    func stop() {
        if let port { CFMachPortInvalidate(port) }
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        port = nil
        source = nil
    }

    fileprivate func handle(_ type: CGEventType, _ event: CGEvent) {
        let deadline = DispatchTime.now() + ClickThruConfiguration.focusBudget
        guard type == .leftMouseDown, port != nil,
            event.flags.intersection(ClickThruConfiguration.clickModifiers).isEmpty,
            event.getIntegerValueField(.mouseEventClickState) == ClickThruConfiguration.firstClickCount
        else { return }

        let point = event.location
        guard focusAvailable.wait(timeout: .now()) == .success else { return }

        let finished = DispatchSemaphore(value: 0)
        focusQueue.async { [focusAvailable, excludedBundleIdentifiers] in
            defer {
                focusAvailable.signal()
                finished.signal()
            }
            WindowFocus.prepareClick(at: point, deadline: deadline, excludedBundleIdentifiers: excludedBundleIdentifiers)
        }
        // Keep the original down, drag and up in order even when Accessibility takes too long.
        _ = finished.wait(timeout: deadline)
    }
}

private let clickEventCallback: CGEventTapCallBack = { _, type, event, context in
    if let context { Unmanaged<ClickEventTap>.fromOpaque(context).takeUnretainedValue().handle(type, event) }
    return Unmanaged.passUnretained(event)
}
