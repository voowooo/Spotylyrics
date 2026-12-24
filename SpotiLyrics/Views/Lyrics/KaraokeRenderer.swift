import SwiftUI

@available(macOS 15.0, *)
struct WordIndex: TextAttribute {
    let index: Int
}

@available(macOS 15.0, *)
struct KaraokeRenderer: TextRenderer {
    let words: [Word]
    let time: Double
    let size: CGFloat
    var focus: Double

    var animatableData: Double {
        get { focus }
        set { focus = newValue }
    }

    private let shortest = 0.3

    private func smooth(_ x: Double) -> Double {
        let t = max(0, min(x, 1))
        return t * t * (3 - 2 * t)
    }

    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        var widths: [Int: Double] = [:]
        for line in layout {
            for run in line {
                if let i = run[WordIndex.self]?.index {
                    widths[i, default: 0] += run.typographicBounds.width
                }
            }
        }

        let soft = Double(size) * 0.9
        let dimmed = 1 - 0.65 * focus
        var drawn: [Int: Double] = [:]

        for line in layout {
            for run in line {
                guard let i = run[WordIndex.self]?.index, words.indices.contains(i) else {
                    context.draw(run)
                    continue
                }
                let word = words[i]
                let duration = max(word.end - word.time, shortest)
                let progress = max(0, min((time - word.time) / duration, 1))
                let rect = run.typographicBounds.rect
                let edge = ((widths[i] ?? 0) + soft) * progress - soft / 2 - drawn[i, default: 0]
                drawn[i, default: 0] += rect.width

                var base = context
                let rise = smooth((time - word.time) / (duration + 0.2))
                base.translateBy(x: 0, y: -Double(size) * 0.05 * rise * focus)

                var dim = base
                dim.opacity = dimmed
                dim.draw(run)
                guard edge + soft / 2 > 0 else { continue }

                let glow = smooth((time - word.time) / 0.25)
                    * (1 - smooth((time - word.time - duration) / 0.6)) * focus

                var lit = base
                let x = rect.minX + edge
                lit.clipToLayer { mask in
                    mask.fill(Path(rect.insetBy(dx: -24, dy: -24)), with: .linearGradient(
                        Gradient(colors: [.black, .clear]),
                        startPoint: CGPoint(x: x - soft / 2, y: rect.midY),
                        endPoint: CGPoint(x: x + soft / 2, y: rect.midY)))
                }
                if glow > 0.01 {
                    lit.addFilter(.shadow(color: .white.opacity(0.65 * glow), radius: size * 0.22))
                }
                lit.draw(run)
            }
        }
    }
}
