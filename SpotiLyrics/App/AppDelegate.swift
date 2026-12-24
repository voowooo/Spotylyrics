import SwiftUI
import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var window: LyricsWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        show()
        window?.toggleFullScreen(nil)
    }

    func show() {
        if window == nil {
            let new = LyricsWindow(
                contentRect: NSRect(x: 0, y: 0, width: 1100, height: 700),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered, defer: false)
            new.titleVisibility = .hidden
            new.titlebarAppearsTransparent = true
            new.appearance = NSAppearance(named: .darkAqua)
            new.isReleasedWhenClosed = false
            new.delegate = self
            new.contentView = NSHostingView(
                rootView: ContentView().frame(minWidth: 900, minHeight: 580))
            new.contentMinSize = NSSize(width: 900, height: 580)
            new.center()
            window = new
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func toggleFullScreen() {
        show()
        window?.toggleFullScreen(nil)
    }

    func windowWillClose(_ notification: Notification) {
        window?.contentView = nil
        window = nil
    }
}
