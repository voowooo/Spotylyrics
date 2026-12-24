import AppKit

final class LyricsWindow: NSWindow {
    private var savedFrame: NSRect?
    var isFull: Bool { savedFrame != nil }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func constrainFrameRect(_ rect: NSRect, to screen: NSScreen?) -> NSRect {
        isFull ? rect : super.constrainFrameRect(rect, to: screen)
    }

    override func toggleFullScreen(_ sender: Any?) {
        if let old = savedFrame {
            savedFrame = nil
            level = .normal
            isMovable = true
            showButtons(true)
            setFrame(old, display: true, animate: true)
        } else if let screen = screen ?? NSScreen.main {
            savedFrame = frame
            level = .statusBar
            isMovable = false
            showButtons(false)
            setFrame(screen.frame, display: true, animate: true)
        }
    }

    private func showButtons(_ visible: Bool) {
        for type in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            standardWindowButton(type)?.isHidden = !visible
        }
    }

    override func resignMain() {
        super.resignMain()
        level = .normal
    }

    override func becomeMain() {
        super.becomeMain()
        if isFull { level = .statusBar }
    }

    override func cancelOperation(_ sender: Any?) {
        if isFull { toggleFullScreen(sender) }
    }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        let keys = event.modifierFlags.intersection([.command, .control, .option, .shift])
        if keys == [.command, .control], event.keyCode == 3 {
            toggleFullScreen(nil)
        } else if keys == .command, event.keyCode == 2 {
            let defaults = UserDefaults.standard
            defaults.set(!defaults.bool(forKey: "debug"), forKey: "debug")
        } else if keys == .command, event.keyCode == 13 {
            close()
        } else if keys == .command, event.keyCode == 12 {
            NSApp.terminate(nil)
        } else {
            return super.performKeyEquivalent(with: event)
        }
        return true
    }
}
