import SwiftUI
import AppKit

struct DebugPanel: View {
    @ObservedObject var player: Player

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            content
        }
        .font(.system(size: 12, design: .monospaced))
        .foregroundStyle(.white)
        .padding(12)
        .frame(width: 340, alignment: .leading)
        .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 10))
    }

    private var content: some View {
        let item = player.found?.item
        let lines = player.lines
        let words = player.current.flatMap { lines.indices.contains($0) ? lines[$0].words.count : nil } ?? 0

        return VStack(alignment: .leading, spacing: 3) {
            link("LRCLIB", item?.id.flatMap { URL(string: "https://lrclib.net/api/get/\($0)") })
            link("All texts", searchURL)
            Divider()
            row("isPlaying", player.isPlaying)
            row("found", !lines.isEmpty)
            row("lineSynced", lines.first?.time != nil)
            row("wordSynced", lines.contains { !$0.words.isEmpty })
            row("hasWordSync", item?.hasWordSync)
            row("hasLyricsfile", item.map { !($0.lyricsfile ?? "").isEmpty })
            row("hasSyncedLyrics", item.map { !($0.syncedLyrics ?? "").isEmpty })
            row("hasPlainLyrics", item.map { !($0.plainLyrics ?? "").isEmpty })
            row("instrumental", item?.instrumental)
            row("artworkLoaded", player.artwork != nil)
            row("fullScreen", (NSApp.keyWindow as? LyricsWindow)?.isFull)
            Divider()
            row("method", player.found?.method)
            row("status", player.status.isEmpty ? "ok" : player.status)
            row("lrclibID", item?.id)
            row("trackID", player.track?.id)
            row("duration", player.track.map { String(format: "%.1f", $0.duration) })
            row("lrclibDuration", item?.duration)
            row("position", String(format: "%.1f", player.position))
            row("line", "\(player.current.map { String($0 + 1) } ?? "-") / \(lines.count)")
            row("word", "\(player.sung) / \(words)")
        }
        .textSelection(.enabled)
    }

    private var searchURL: URL? {
        guard let t = player.track else { return nil }
        var c = URLComponents(string: "https://lrclib.net/api/search")!
        c.queryItems = [URLQueryItem(name: "track_name", value: t.name),
                        URLQueryItem(name: "artist_name", value: t.artist)]
        return c.url
    }

    @ViewBuilder
    private func link(_ title: String, _ url: URL?) -> some View {
        if let url {
            Link("\(title) ↗", destination: url).foregroundStyle(.cyan)
        } else {
            Text("\(title): -")
        }
    }

    private func row(_ name: String, _ value: Any?) -> some View {
        let text = value.map { "\($0)" } ?? "-"
        return HStack(alignment: .top) {
            Text(name).foregroundStyle(.white.opacity(0.6))
            Spacer()
            Text(text)
                .foregroundStyle(text == "true" ? .green : text == "false" ? .red : .white)
                .multilineTextAlignment(.trailing)
        }
    }
}
