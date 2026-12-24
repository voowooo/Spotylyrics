import SwiftUI
import AppKit

@MainActor
final class Player: ObservableObject {
    @Published var track: Track?
    @Published var isPlaying = false
    @Published var artwork: NSImage?
    @Published var lines: [Line] = [] { didSet { schedule() } }
    @Published var status = "Включи трек в Spotify"
    @Published private(set) var current: Int?
    @Published private(set) var sung = 0
    @Published private(set) var found: Lyrics.Found?

    private var sampledPosition = 0.0
    private var sampledAt = Date()
    private var lineTask: Task<Void, Never>?
    private var request = 0

    var position: Double {
        guard isPlaying, let track else { return sampledPosition }
        return min(sampledPosition + Date().timeIntervalSince(sampledAt), track.duration)
    }

    func run() async {
        while !Task.isCancelled {
            await poll()
            try? await Task.sleep(nanoseconds: 3_000_000_000)
        }
        lineTask?.cancel()
    }

    private func schedule() {
        lineTask?.cancel()
        lineTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let now = self.position + 0.25
                let index = self.lines.lastIndex { ($0.time ?? .infinity) <= now }
                if index != self.current { self.current = index }

                let words = index.map { self.lines[$0].words } ?? []
                let wordNow = self.position + 0.05
                let count = words.filter { $0.time <= wordNow }.count
                if count != self.sung { self.sung = count }

                let nextLine = self.lines.compactMap(\.time).first { $0 > now }.map { $0 - now }
                let nextWord = words.map(\.time).first { $0 > wordNow }.map { $0 - wordNow }
                guard self.isPlaying,
                      let delay = [nextLine, nextWord].compactMap({ $0 }).min() else { return }
                try? await Task.sleep(nanoseconds: UInt64(max(delay, 0.02) * 1_000_000_000))
            }
        }
    }

    private func stop(_ message: String) {
        lineTask?.cancel()
        if track != nil { track = nil }
        if isPlaying { isPlaying = false }
        if status != message { status = message }
    }

    func poll() async {
        request += 1
        let number = request
        let started = Date()
        let reply = await Spotify.state()
        guard number == request, !Task.isCancelled else { return }

        guard let r = reply else {
            stop("Нет доступа к Spotify. Разреши его: Настройки → Конфиденциальность → Автоматизация")
            return
        }
        guard r.count == 8 else {
            stop("Включи трек в Spotify")
            return
        }
        let new = Track(id: r[0], name: r[1], artist: r[2], album: r[3],
                        artworkURL: URL(string: r[4]),
                        duration: (Double(r[5]) ?? 0) / 1000)
        let playing = r[7] == "true"
        sampledPosition = (Double(r[6]) ?? 0) / 1000
        sampledAt = playing ? started.addingTimeInterval(Date().timeIntervalSince(started) / 2) : Date()
        if playing != isPlaying { isPlaying = playing }

        if new.id != track?.id {
            track = new
            artwork = nil
            found = nil
            lines = []
            status = "Ищу текст…"
            Task { await loadArtwork(new) }
            Task { await loadLyrics(new) }
        } else {
            schedule()
        }
    }

    private func loadArtwork(_ t: Track) async {
        guard let url = t.artworkURL,
              let (data, _) = try? await URLSession.shared.data(from: url),
              track?.id == t.id else { return }
        artwork = NSImage(data: data)
    }

    private func loadLyrics(_ t: Track) async {
        do {
            let result = try await Lyrics.load(t)
            guard track?.id == t.id else { return }
            found = result
            lines = result.lines
            status = result.lines.isEmpty ? "Текст для этого трека не найден" : ""
        } catch {
            guard track?.id == t.id else { return }
            status = "Не удалось загрузить текст. Проверь интернет"
        }
    }

    func command(_ c: String) {
        Task {
            await Spotify.send(c)
            await poll()
        }
    }

    func seek(_ seconds: Double) {
        sampledPosition = seconds
        sampledAt = Date()
        schedule()
        command("set player position to \(Int(seconds))")
    }
}
