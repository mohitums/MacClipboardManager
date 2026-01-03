import AppKit
import SwiftUI

@MainActor
class PopupWindowController {
    private var window: NSPanel?
    private let storage: ClipboardStorage
    private let monitor: ClipboardMonitor
    private var actionHandler: PopupActionHandler?

    init(storage: ClipboardStorage, monitor: ClipboardMonitor) {
        self.storage = storage
        self.monitor = monitor
    }

    var isVisible: Bool {
        window?.isVisible ?? false
    }

    func toggle() {
        if isVisible {
            hide()
        } else {
            show()
        }
    }

    func show() {
        // Always recreate the window to reset state (search text, selection)
        createWindow()

        guard let window = window else { return }

        // Center on screen
        if let screen = NSScreen.main {
            let screenFrame = screen.visibleFrame
            let windowSize = window.frame.size
            let x = screenFrame.midX - windowSize.width / 2
            let y = screenFrame.midY - windowSize.height / 2 + 100
            window.setFrameOrigin(NSPoint(x: x, y: y))
        }

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func hide() {
        window?.orderOut(nil)
        window = nil
        actionHandler = nil
    }

    private func createWindow() {
        // Close existing window if any
        window?.orderOut(nil)
        window = nil

        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 400),
            styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        panel.isFloatingPanel = true
        panel.level = .floating
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = true
        panel.becomesKeyOnlyIfNeeded = false

        // Create action handler and set up callbacks
        let handler = PopupActionHandler()
        handler.onSelect = { [weak self] item in
            self?.selectItem(item)
        }
        handler.onDismiss = { [weak self] in
            self?.hide()
        }
        self.actionHandler = handler

        let popupView = ClipboardPopupView(
            storage: storage,
            actionHandler: handler
        )

        panel.contentView = NSHostingView(rootView: popupView)

        self.window = panel
    }

    private func selectItem(_ item: ClipboardItem) {
        // Mark as internal copy so monitor doesn't re-add it
        monitor.markNextCopyAsInternal()

        // Copy to clipboard
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)

        // Hide the popup
        hide()
    }
}
