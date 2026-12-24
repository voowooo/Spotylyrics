import Foundation

enum Lyrics {
    struct Item: Decodable {
        let duration: Double?
        let syncedLyrics: String?
        let plainLyrics: String?
        let id: Int?
        let lyricsfile: String?
        let hasWordSync: Bool?
        let instrumental: Bool?
    }

    struct Found {
        let lines: [Line]
        let item: Item?
        let method: String
    }

    private static func get(_ path: String, _ query: [String: String] = [:]) async -> Item? {
        var c = URLComponents(string: "https://lrclib.net/api/" + path)!
        if !query.isEmpty { c.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) } }
        guard let (data, _) = try? await URLSession.shared.data(from: c.url!) else { return nil }
        return try? JSONDecoder().decode(Item.self, from: data)
    }

    private static func wordSynced(_ item: Item) -> [Line]? {
        let lines = parseLyricsfile(item.lyricsfile ?? "")
        return lines.contains { !$0.words.isEmpty } ? lines : nil
    }

    static func search(_ query: [String: String]) async throws -> [Item] {
        var c = URLComponents(string: "https://lrclib.net/api/search")!
        c.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        let (data, _) = try await URLSession.shared.data(from: c.url!)
        return try JSONDecoder().decode([Item].self, from: data)
    }

    static func load(_ t: Track) async throws -> Found {
        let clean = t.name.replacingOccurrences(
            of: #"\s+-\s+.*$|\s*[\(\[].*?[\)\]]"#, with: "", options: .regularExpression)

        async let exact = get("get", ["track_name": t.name, "artist_name": t.artist,
                                      "album_name": t.album,
                                      "duration": String(Int(t.duration.rounded()))])
        async let full = try? search(["track_name": t.name, "artist_name": t.artist])
        async let short = try? search(["track_name": clean, "artist_name": t.artist])
        async let free = try? search(["q": "\(t.artist) \(clean)"])
        let answers = await [full, short, free]
        let first = await exact
        if first == nil, answers.allSatisfy({ $0 == nil }) { throw URLError(.cannotLoadFromNetwork) }

        let distance = { (i: Item) in abs((i.duration ?? 0) - t.duration) }
        var seen = Set<Int>()
        let items = ([first].compactMap { $0 } + answers.flatMap { $0 ?? [] })
            .filter { item in distance(item) < 8 && item.id.map { seen.insert($0).inserted } ?? true }
            .sorted { distance($0) < distance($1) }

        var candidates: [(found: Found, rank: Int, size: Int)] = []
        var requests = 0

        func add(_ lines: [Line], _ item: Item, _ method: String, _ rank: Int) {
            let size = lines.reduce(0) { $0 + $1.text.filter { $0.isLetter || $0.isNumber }.count }
            if size > 0 {
                candidates.append((Found(lines: lines, item: item, method: method), rank, size))
            }
        }

        for var item in items {
            if item.hasWordSync == true, item.lyricsfile == nil,
               let id = item.id, requests < 3 {
                requests += 1
                item = await get("get/\(id)") ?? item
            }
            if let lines = wordSynced(item) { add(lines, item, "по словам", 2) }
            add(parse(item.syncedLyrics ?? ""), item, "по строкам", 1)
            let plain = (item.plainLyrics ?? "")
                .replacingOccurrences(of: #"\[\d+:\d+(\.\d+)?\]"#, with: "", options: .regularExpression)
                .split(whereSeparator: \.isNewline).enumerated().map {
                    Line(id: $0.offset, time: nil,
                         text: $0.element.trimmingCharacters(in: .whitespaces))
                }
            add(plain, item, "без таймингов", 0)
        }

        let timed = candidates.filter { $0.rank > 0 }
        let pool = timed.isEmpty ? candidates : timed
        let longest = pool.map(\.size).max() ?? 0
        let close = pool.filter { $0.size * 100 >= longest * 95 }
        let best = close.max { ($0.rank, $0.size) < ($1.rank, $1.size) }

        guard let best else { return Found(lines: [], item: nil, method: "не найдено") }
        return Found(lines: best.found.lines, item: best.found.item,
                     method: "\(best.found.method), \(best.size) букв из \(candidates.count) вариантов")
    }
}
