import SwiftUI

struct LyricsView: View, Equatable {
    let lines: [Line]
    let current: Int?
    let sung: Int
    let playing: Bool
    let clock: () -> Double
    let size: CGSize
    let seek: (Double) -> Void

    static func == (a: Self, b: Self) -> Bool {
        a.current == b.current && a.sung == b.sung && a.playing == b.playing && a.size == b.size && a.lines.count == b.lines.count
    }

    var body: some View {
        let synced = lines.first?.time != nil
        let font = max(22, size.width * 0.045)

        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: font * 0.7) {
                    ForEach(lines) { line in
                        let active = !synced || line.id == current
                        LineView(line: line, active: active,
                                 near: abs(line.id - (current ?? 0)) <= 10,
                                 sung: line.id == current ? sung : 0,
                                 size: synced ? font : font * 0.7,
                                 playing: playing, clock: clock)
                            .equatable()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture { if let t = line.time { seek(t) } }
                            .id(line.id)
                    }
                }
                .padding(.vertical, size.height * 0.35)
            }
            .onAppear { proxy.scrollTo(current ?? 0, anchor: UnitPoint(x: 0.5, y: 0.35)) }
            .onChange(of: current) { _, new in
                withAnimation(.easeInOut(duration: 0.4)) {
                    proxy.scrollTo(new ?? 0, anchor: UnitPoint(x: 0.5, y: 0.35))
                }
            }
        }
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0),
                                     .init(color: .black, location: 0.15),
                                     .init(color: .black, location: 0.8),
                                     .init(color: .clear, location: 1)],
                             startPoint: .top, endPoint: .bottom))
        .overlay(alignment: .bottomLeading) {
            if !synced {
                Text("Для этого трека нет синхронного текста")
                    .font(.callout).foregroundStyle(.white.opacity(0.6))
                    .padding(.bottom, 16)
            }
        }
    }
}
