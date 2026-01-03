import SwiftUI
import AppKit

// Coordinator class to handle actions - works better with SwiftUI than closures
@MainActor
class PopupActionHandler: ObservableObject {
    var onSelect: ((ClipboardItem) -> Void)?
    var onDismiss: (() -> Void)?

    func select(_ item: ClipboardItem) {
        onSelect?(item)
    }

    func dismiss() {
        onDismiss?()
    }
}

struct ClipboardPopupView: View {
    @ObservedObject var storage: ClipboardStorage
    @ObservedObject var actionHandler: PopupActionHandler
    @State private var searchText = ""
    @State private var selectedIndex = 0

    private var filteredItems: [ClipboardItem] {
        storage.search(searchText)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            SearchBarView(
                searchText: $searchText,
                selectedIndex: $selectedIndex,
                filteredItems: filteredItems,
                actionHandler: actionHandler
            )

            Divider()

            // Items list
            if filteredItems.isEmpty {
                EmptyStateView(hasItems: !storage.items.isEmpty)
            } else {
                ItemsListView(
                    filteredItems: filteredItems,
                    selectedIndex: $selectedIndex,
                    actionHandler: actionHandler
                )
            }
        }
        .frame(width: 600, height: 400)
        .background(Color(NSColor.windowBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 20)
        .onAppear {
            selectedIndex = 0
        }
        .onChange(of: searchText) { _, _ in
            selectedIndex = 0
        }
    }
}

struct SearchBarView: View {
    @Binding var searchText: String
    @Binding var selectedIndex: Int
    let filteredItems: [ClipboardItem]
    let actionHandler: PopupActionHandler

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            SearchTextField(
                text: $searchText,
                placeholder: "Search clipboard history...",
                onArrowUp: { moveSelection(by: -1) },
                onArrowDown: { moveSelection(by: 1) },
                onEnter: { selectCurrentItem() },
                onEscape: { actionHandler.dismiss() }
            )
            .frame(height: 22)

            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Color(NSColor.controlBackgroundColor))
    }

    private func moveSelection(by offset: Int) {
        let newIndex = selectedIndex + offset
        if newIndex >= 0 && newIndex < filteredItems.count {
            selectedIndex = newIndex
        }
    }

    private func selectCurrentItem() {
        guard !filteredItems.isEmpty, selectedIndex < filteredItems.count else { return }
        actionHandler.select(filteredItems[selectedIndex])
    }
}

struct EmptyStateView: View {
    let hasItems: Bool

    var body: some View {
        VStack {
            Spacer()
            if !hasItems {
                Text("No clipboard history yet")
                    .foregroundColor(.secondary)
                Text("Copy something to get started")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                Text("No matches found")
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}

struct ItemsListView: View {
    let filteredItems: [ClipboardItem]
    @Binding var selectedIndex: Int
    let actionHandler: PopupActionHandler

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(filteredItems.enumerated()), id: \.element.id) { index, item in
                        ClipboardItemRow(
                            item: item,
                            isSelected: index == selectedIndex
                        )
                        .id(index)
                        .onTapGesture {
                            selectedIndex = index
                            actionHandler.select(item)
                        }
                    }
                }
            }
            .onChange(of: selectedIndex) { _, newValue in
                withAnimation(.easeInOut(duration: 0.1)) {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }
}

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.preview)
                    .font(.system(size: 13))
                    .lineLimit(2)
                    .foregroundColor(isSelected ? .white : .primary)

                Text(item.formattedTime)
                    .font(.caption)
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
            }

            Spacer()

            if isSelected {
                Text("Enter to copy")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(4)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isSelected ? Color.accentColor : Color.clear)
        .contentShape(Rectangle())
    }
}

// Custom TextField that forwards arrow keys and other navigation keys
struct SearchTextField: NSViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var onArrowUp: () -> Void
    var onArrowDown: () -> Void
    var onEnter: () -> Void
    var onEscape: () -> Void

    func makeNSView(context: Context) -> CustomSearchField {
        let textField = CustomSearchField()
        textField.placeholderString = placeholder
        textField.delegate = context.coordinator
        textField.isBordered = false
        textField.backgroundColor = .clear
        textField.focusRingType = .none
        textField.font = .systemFont(ofSize: 14)
        textField.target = context.coordinator
        textField.action = #selector(Coordinator.onEnterPressed)

        context.coordinator.onArrowUp = onArrowUp
        context.coordinator.onArrowDown = onArrowDown
        context.coordinator.onEnter = onEnter
        context.coordinator.onEscape = onEscape
        textField.coordinator = context.coordinator

        // Make it first responder after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            textField.window?.makeFirstResponder(textField)
        }

        return textField
    }

    func updateNSView(_ nsView: CustomSearchField, context: Context) {
        if nsView.stringValue != text {
            nsView.stringValue = text
        }
        context.coordinator.onArrowUp = onArrowUp
        context.coordinator.onArrowDown = onArrowDown
        context.coordinator.onEnter = onEnter
        context.coordinator.onEscape = onEscape
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: SearchTextField
        var onArrowUp: (() -> Void)?
        var onArrowDown: (() -> Void)?
        var onEnter: (() -> Void)?
        var onEscape: (() -> Void)?

        init(_ parent: SearchTextField) {
            self.parent = parent
        }

        func controlTextDidChange(_ obj: Notification) {
            if let textField = obj.object as? NSTextField {
                parent.text = textField.stringValue
            }
        }

        @objc func onEnterPressed() {
            onEnter?()
        }

        func handleArrowUp() {
            onArrowUp?()
        }

        func handleArrowDown() {
            onArrowDown?()
        }

        func handleEscape() {
            onEscape?()
        }
    }
}

class CustomSearchField: NSTextField {
    weak var coordinator: SearchTextField.Coordinator?

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 126: // Up arrow
            coordinator?.handleArrowUp()
        case 125: // Down arrow
            coordinator?.handleArrowDown()
        case 36: // Enter/Return
            coordinator?.onEnter?()
        case 53: // Escape
            coordinator?.handleEscape()
        default:
            super.keyDown(with: event)
        }
    }

    // Allow the text field to handle these keys without beeping
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        switch event.keyCode {
        case 126, 125: // Arrow keys
            keyDown(with: event)
            return true
        case 36: // Enter
            keyDown(with: event)
            return true
        case 53: // Escape
            keyDown(with: event)
            return true
        default:
            return super.performKeyEquivalent(with: event)
        }
    }
}
