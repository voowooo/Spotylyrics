import SwiftUI

struct MenuContent: View {
    let app: AppDelegate
    @AppStorage("debug") private var debug = false

    var body: some View {
        Button("Show SpotiLyrics") { app.show() }
        Button("Fullscreen (⌃⌘F)") { app.toggleFullScreen() }
        Toggle("Debug (⌘D)", isOn: $debug)
        Divider()
        Button("Exit") { NSApp.terminate(nil) }
    }
}
