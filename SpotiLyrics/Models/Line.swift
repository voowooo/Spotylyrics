struct Word {
    let time: Double
    var end: Double
    let text: String
}

struct Line: Identifiable {
    let id: Int
    let time: Double?
    let text: String
    var words: [Word] = []
}
