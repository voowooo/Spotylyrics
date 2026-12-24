import SwiftUI

struct LineView: View, Equatable {
    let line: Line
    let active, near: Bool
    let sung: Int
    let size: CGFloat
    let playing: Bool
    let clock: () -> Double

    static func == (a: Self, b: Self) -> Bool {
        a.line.id == b.line.id && a.line.text == b.line.text && a.active == b.active
            && a.near == b.near && a.sung == b.sung && a.size == b.size
            && a.playing == b.playing
    }

    private var content: Text {
        guard active, !line.words.isEmpty else {
            return Text(line.text).foregroundStyle(.white)
        }
        return line.words.enumerated().reduce(Text("")) { result, item in
            result + Text(item.element.text)
                .foregroundStyle(.white.opacity(item.offset < sung ? 1 : 0.35))
        }
    }

    @ViewBuilder
    private var text: some View {
        if #available(macOS 15.0, *), !line.words.isEmpty {
            TimelineView(.animation(minimumInterval: 1.0 / 60, paused: !active || !playing)) { _ in
                line.words.enumerated()
                    .reduce(Text("")) { result, item in
                        result + Text(item.element.text)
                            .customAttribute(WordIndex(index: item.offset))
                    }
                    .foregroundStyle(.white)
                    .textRenderer(KaraokeRenderer(words: line.words,
                                                  time: active ? clock() : .infinity,
                                                  size: size, focus: active ? 1 : 0))
            }
        } else {
            content
        }
    }

    var body: some View {
        text
            .font(.system(size: size, weight: .bold))
            .opacity(active ? 1 : 0.35)
            .scaleEffect(active ? 1 : 0.92, anchor: .leading)
            .blur(radius: active || !near ? 0 : 2)
            .animation(.easeInOut(duration: 0.45), value: active)
    }
}
