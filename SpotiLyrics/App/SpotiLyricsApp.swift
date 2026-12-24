import SwiftUI

@main
struct SpotiLyricsApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var app

    var body: some Scene {
        MenuBarExtra("SpotiLyrics", systemImage: "music.note") {
            MenuContent(app: app)
        }
    }
}
