import SwiftUI
import AppKit

struct MovingBackground: NSViewRepresentable {
    let image: CGImage?
    let isPlaying: Bool

    func makeNSView(context: Context) -> BackgroundView { BackgroundView() }

    func updateNSView(_ view: BackgroundView, context: Context) {
        view.image = image
        view.setPlaying(isPlaying)
    }
}
