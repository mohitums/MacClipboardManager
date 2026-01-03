import AppKit
import Carbon.HIToolbox

class HotkeyManager {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private static var callback: (() -> Void)?

    var onHotKeyPressed: (() -> Void)? {
        didSet {
            HotkeyManager.callback = onHotKeyPressed
        }
    }

    init() {}

    func register() {
        // Create event tap for key down events
        let eventMask = (1 << CGEventType.keyDown.rawValue)

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { proxy, type, event, refcon -> Unmanaged<CGEvent>? in
                // Check for Cmd + Option + C
                let flags = event.flags
                let keyCode = event.getIntegerValueField(.keyboardEventKeycode)

                let hasCmd = flags.contains(.maskCommand)
                let hasOption = flags.contains(.maskAlternate)
                let hasNoShift = !flags.contains(.maskShift)
                let hasNoCtrl = !flags.contains(.maskControl)
                let isKeyC = keyCode == kVK_ANSI_C

                if hasCmd && hasOption && hasNoShift && hasNoCtrl && isKeyC {
                    DispatchQueue.main.async {
                        HotkeyManager.callback?()
                    }
                    // Consume the event so it doesn't propagate
                    return nil
                }

                return Unmanaged.passRetained(event)
            },
            userInfo: nil
        ) else {
            print("Failed to create event tap. Make sure the app has Accessibility permissions.")
            print("Go to System Settings > Privacy & Security > Accessibility and add this app.")
            requestAccessibilityPermission()
            return
        }

        eventTap = tap

        // Create a run loop source and add it to the current run loop
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)

        // Enable the event tap
        CGEvent.tapEnable(tap: tap, enable: true)

        print("Global hotkey registered: Cmd + Option + C")
    }

    func unregister() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil
    }

    private func requestAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }
}
