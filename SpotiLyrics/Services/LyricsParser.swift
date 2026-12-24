import Foundation

extension Lyrics {
    static func parseLyricsfile(_ yaml: String) -> [Line] {
        struct Draft { var text = ""; var start: Double?; var words: [(text: String, start: Double?, end: Double?)] = [] }
        var drafts: [Draft] = []
        var inLines = false, inWords = false
        var lineIndent: Int?

        for row in yaml.split(whereSeparator: \.isNewline) {
            let indent = row.prefix { $0 == " " }.count
            var body = row.dropFirst(indent)
            let isItem = body.hasPrefix("- ")

            if indent == 0, !isItem {
                inLines = body.hasPrefix("lines:")
                continue
            }
            guard inLines else { continue }

            if isItem {
                body = body.dropFirst(2)
                if lineIndent == nil { lineIndent = indent }
                if inWords, indent > lineIndent!, !drafts.isEmpty {
                    drafts[drafts.count - 1].words.append(("", nil, nil))
                } else {
                    drafts.append(Draft())
                    inWords = false
                }
            }
            guard !drafts.isEmpty, let colon = body.firstIndex(of: ":") else { continue }
            let key = body[..<colon].trimmingCharacters(in: .whitespaces)
            let value = scalar(body[body.index(after: colon)...].trimmingCharacters(in: .whitespaces))
            let i = drafts.count - 1

            if key == "words" {
                inWords = true
            } else if inWords, indent > lineIndent ?? 0, !drafts[i].words.isEmpty {
                let j = drafts[i].words.count - 1
                if key == "text" { drafts[i].words[j].text = value }
                if key == "start_ms" { drafts[i].words[j].start = Double(value) }
                if key == "end_ms" { drafts[i].words[j].end = Double(value) }
            } else {
                if key == "text" { drafts[i].text = value }
                if key == "start_ms" { drafts[i].start = Double(value) }
            }
        }

        var result = drafts.compactMap { d in d.start.map { (d, $0) } }
            .enumerated().map { n, pair in
                let (d, start) = pair
                let words = d.words.compactMap { w in
                    w.start.map { Word(time: $0 / 1000, end: (w.end ?? 0) / 1000, text: w.text) }
                }
                return Line(id: n, time: start / 1000,
                            text: d.text.isEmpty ? "♪" : d.text, words: words)
            }

        for i in result.indices {
            for j in result[i].words.indices where result[i].words[j].end <= result[i].words[j].time {
                let start = result[i].words[j].time
                let next = j + 1 < result[i].words.count ? result[i].words[j + 1].time
                    : i + 1 < result.count ? result[i + 1].time : nil
                result[i].words[j].end = max(min(next ?? start + 0.5, start + 1.2), start + 0.05)
            }
        }
        return result
    }

    private static func scalar(_ v: String) -> String {
        if v.count >= 2, v.hasPrefix("'"), v.hasSuffix("'") {
            return v.dropFirst().dropLast().replacingOccurrences(of: "''", with: "'")
        }
        if v.count >= 2, v.hasPrefix("\""),
           let decoded = try? JSONDecoder().decode(String.self, from: Data(v.utf8)) {
            return decoded
        }
        return v
    }

    static func parse(_ lrc: String) -> [Line] {
        lrc.split(whereSeparator: \.isNewline).compactMap { raw -> (Double, String)? in
            let row = raw.drop { $0.isWhitespace }
            guard row.first == "[", let end = row.firstIndex(of: "]") else { return nil }
            let p = row[row.index(after: row.startIndex)..<end].split(separator: ":")
            guard p.count == 2, let m = Double(p[0]), let s = Double(p[1]) else { return nil }
            let text = row[row.index(after: end)...].trimmingCharacters(in: .whitespaces)
            return (m * 60 + s, text.isEmpty ? "♪" : text)
        }
        .sorted { $0.0 < $1.0 }
        .enumerated().map { Line(id: $0.offset, time: $0.element.0, text: $0.element.1) }
    }
}
