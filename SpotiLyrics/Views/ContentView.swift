import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var player = Player()
    @AppStorage("debug") private var debug = false

    var body: some View {
        GeometryReader { g in
            let art = min(g.size.width * 0.34, g.size.height * 0.58)
            ZStack {
                if let track = player.track {
                    HStack(spacing: g.size.width * 0.07) {
                        left(track, art)
                        Group {
                            if player.lines.isEmpty {
                                Text(player.status).font(.title2.bold())
                                    .foregroundStyle(.white.opacity(0.5))
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                            } else {
                                LyricsView(lines: player.lines, current: player.current, sung: player.sung,
                                           playing: player.isPlaying, clock: { player.position },
                                           size: g.size, seek: player.seek)
                                    .equatable()
                                    .id(track.id)
                            }
                        }
                    }
                    .padding(.horizontal, g.size.width * 0.06)
                } else {
                    Text(player.status).font(.title.bold())
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(40)
                }
            }
            .frame(width: g.size.width, height: g.size.height)
        }
        .background(Background(image: player.artwork, isPlaying: player.isPlaying))
        .overlay(alignment: .bottomTrailing) {
            if debug { DebugPanel(player: player).padding(12) }
        }
        .overlay(alignment: .topLeading) {
            Button { debug.toggle() } label: {
                Image(systemName: "ladybug").frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white.opacity(debug ? 1 : 0.3))
            .help("Отладка (⌘D)")
            .padding(.leading, 90)
            .padding(.top, 4)
        }
        .overlay(alignment: .topTrailing) {
            Button {
                NSApp.keyWindow?.toggleFullScreen(nil)
            } label: {
                Image(systemName: "arrow.up.left.and.arrow.down.right")
                    .font(.system(size: 14, weight: .semibold))
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white.opacity(0.5))
            .help("Полный экран (⌃⌘F, выход: Esc)")
            .padding(12)
        }
        .task { await player.run() }
        .onReceive(DistributedNotificationCenter.default().publisher(
            for: Notification.Name("com.spotify.client.PlaybackStateChanged"))
            .receive(on: DispatchQueue.main)) { _ in Task { await player.poll() } }
    }

    private func left(_ track: Track, _ art: CGFloat) -> some View {
        VStack(spacing: 16) {
            Group {
                if let image = player.artwork {
                    Image(nsImage: image).resizable().scaledToFill()
                } else {
                    Color.white.opacity(0.1)
                }
            }
            .frame(width: art, height: art)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.45), radius: 30, y: 18)
            .scaleEffect(player.isPlaying ? 1 : 0.85)
            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: player.isPlaying)

            VStack(spacing: 2) {
                Text(track.name).font(.system(size: 24, weight: .bold)).foregroundStyle(.white)
                Text(track.artist).font(.system(size: 19)).foregroundStyle(.white.opacity(0.65))
            }
            .lineLimit(1)

            Timeline(player: player, duration: track.duration)

            HStack(spacing: 44) {
                button("backward.fill", 24) { player.command("previous track") }
                button(player.isPlaying ? "pause.fill" : "play.fill", 36) { player.command("playpause") }
                    .keyboardShortcut(.space, modifiers: [])
                button("forward.fill", 24) { player.command("next track") }
            }
        }
        .frame(width: art)
    }

    private func button(_ icon: String, _ size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: size)).frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .foregroundStyle(.white)
    }
}
