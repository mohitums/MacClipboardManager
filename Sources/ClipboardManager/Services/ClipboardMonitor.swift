import AppKit
import Combine

@MainActor
class ClipboardMonitor: ObservableObject {
    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let storage: ClipboardStorage
    private var isInternalCopy = false

    init(storage: ClipboardStorage) {
        self.storage = storage
        self.lastChangeCount = NSPasteboard.general.changeCount
    }

    func start() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkClipboard()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func markNextCopyAsInternal() {
        isInternalCopy = true
    }

    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        let currentCount = pasteboard.changeCount

        guard currentCount != lastChangeCount else { return }
        lastChangeCount = currentCount

        // Skip if this was our own copy operation
        if isInternalCopy {
            isInternalCopy = false
            return
        }

        // Get string content
        guard let content = pasteboard.string(forType: .string) else { return }

        storage.add(content)
    }
}
