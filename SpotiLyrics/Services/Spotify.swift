import Foundation

enum Spotify {
    private static let query = """
    if application "Spotify" is not running then return ""
    tell application "Spotify"
        if player state is stopped then return ""
        set t to current track
        set ms to round (player position * 1000)
        return (id of t) & linefeed & (name of t) & linefeed & (artist of t) & linefeed & (album of t) & linefeed & (artwork url of t) & linefeed & (duration of t) & linefeed & ms & linefeed & ((player state is playing) as text)
    end tell
    """

    private static func run(_ source: String) async -> String? {
        await Task.detached(priority: .userInitiated) { () -> String? in
            let process = Process()
            let pipe = Pipe()
            process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
            process.arguments = ["-e", source]
            process.standardOutput = pipe
            do { try process.run() } catch { return nil }
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { return nil }
            return String(decoding: data, as: UTF8.self).trimmingCharacters(in: .newlines)
        }.value
    }

    static func state() async -> [String]? {
        await run(query)?.components(separatedBy: "\n")
    }

    static func send(_ command: String) async {
        _ = await run("tell application \"Spotify\" to \(command)")
    }
}
