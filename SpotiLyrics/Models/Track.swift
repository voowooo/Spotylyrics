import Foundation

struct Track: Equatable {
    let id, name, artist, album: String
    let artworkURL: URL?
    let duration: Double
}
