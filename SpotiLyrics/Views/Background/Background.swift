import SwiftUI
import AppKit
import CoreImage

struct Background: View {
    let image: NSImage?
    let isPlaying: Bool
    @State private var soft: CGImage?

    var body: some View {
        ZStack {
            Color(white: 0.12)
            MovingBackground(image: soft, isPlaying: isPlaying)
            Color.black.opacity(0.35)
        }
        .ignoresSafeArea()
        .onChange(of: image, initial: true) { _, new in
            soft = new.flatMap(Self.soften)
        }
    }

    private static func soften(_ image: NSImage) -> CGImage? {
        guard let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        let source = CIImage(cgImage: cg)
        let scale = 256 / max(source.extent.width, source.extent.height)
        let small = source.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let blurred = small.clampedToExtent()
            .applyingGaussianBlur(sigma: 28)
            .applyingFilter("CIColorControls", parameters: [kCIInputSaturationKey: 1.7])
            .cropped(to: small.extent)
        return CIContext().createCGImage(blurred, from: small.extent)
    }
}
