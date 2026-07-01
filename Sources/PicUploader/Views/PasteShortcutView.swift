import AppKit
import SwiftUI

struct PasteShortcutView: NSViewRepresentable {
    let onPaste: () -> Void

    func makeNSView(context: Context) -> PasteCaptureNSView {
        PasteCaptureNSView(onPaste: onPaste)
    }

    func updateNSView(_ nsView: PasteCaptureNSView, context: Context) {
        nsView.onPaste = onPaste
        DispatchQueue.main.async {
            nsView.window?.makeFirstResponder(nsView)
        }
    }
}

final class PasteCaptureNSView: NSView {
    var onPaste: () -> Void

    init(onPaste: @escaping () -> Void) {
        self.onPaste = onPaste
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        nil
    }

    override var acceptsFirstResponder: Bool {
        true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.window?.makeFirstResponder(self)
        }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard event.modifierFlags.intersection(.deviceIndependentFlagsMask).contains(.command),
              event.charactersIgnoringModifiers?.lowercased() == "v" else {
            return super.performKeyEquivalent(with: event)
        }
        onPaste()
        return true
    }
}
