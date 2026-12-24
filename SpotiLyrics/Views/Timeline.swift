import SwiftUI

struct Timeline: View {
    @ObservedObject var player: Player
    let duration: Double
    @State private var drag: Double?

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { _ in
            bar(drag ?? player.position)
        }
    }

    private func bar(_ shown: Double) -> some View {
        VStack(spacing: 6) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.22))
                    Capsule().fill(.white.opacity(0.8))
                        .frame(width: g.size.width * min(shown / max(duration, 1), 1))
                }
                .frame(height: drag == nil ? 6 : 10)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { drag = max(0, min($0.location.x / g.size.width, 1)) * duration }
                    .onEnded { _ in
                        if let drag { player.seek(drag) }
                        drag = nil
                    })
            }
            .frame(height: 16)
            HStack {
                Text(time(shown))
                Spacer()
                Text("-" + time(duration - shown))
            }
            .font(.system(size: 12, weight: .medium).monospacedDigit())
            .foregroundStyle(.white.opacity(0.6))
        }
    }

    private func time(_ s: Double) -> String {
        let v = max(0, Int(s))
        return String(format: "%d:%02d", v / 60, v % 60)
    }
}
