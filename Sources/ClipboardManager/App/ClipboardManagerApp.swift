import SwiftUI
import AppKit

@main
struct ClipboardManagerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var storage: ClipboardStorage!
    private var monitor: ClipboardMonitor!
    private var hotkeyManager: HotkeyManager!
    private var popupController: PopupWindowController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Initialize services
        storage = ClipboardStorage()
        monitor = ClipboardMonitor(storage: storage)
        hotkeyManager = HotkeyManager()
        popupController = PopupWindowController(storage: storage, monitor: monitor)

        // Start clipboard monitoring
        monitor.start()

        // Register global hotkey
        hotkeyManager.onHotKeyPressed = { [weak self] in
            self?.popupController.toggle()
        }
        hotkeyManager.register()

        // Setup menu bar
        setupMenuBar()

        // Hide dock icon (menu bar app only)
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationWillTerminate(_ notification: Notification) {
        monitor.stop()
        hotkeyManager.unregister()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard Manager")
            button.action = #selector(statusBarButtonClicked)
            button.target = self
        }

        let menu = NSMenu()

        menu.addItem(NSMenuItem(title: "Show Clipboard History", action: #selector(showPopup), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())

        let itemCountItem = NSMenuItem(title: "Items: \(storage.items.count)", action: nil, keyEquivalent: "")
        itemCountItem.isEnabled = false
        menu.addItem(itemCountItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Clear History", action: #selector(clearHistory), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    @objc private func statusBarButtonClicked() {
        popupController.toggle()
    }

    @objc private func showPopup() {
        popupController.show()
    }

    @objc private func clearHistory() {
        let alert = NSAlert()
        alert.messageText = "Clear Clipboard History?"
        alert.informativeText = "This will delete all clipboard history. This action cannot be undone."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Clear")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            storage.clear()
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
