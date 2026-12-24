import AppKit

final class BackgroundView: NSView {
    private let stage = CALayer()
    private let base = CALayer()
    private let blobs = [CALayer(), CALayer(), CALayer()]
    private var laidOut = CGSize.zero

    var image: CGImage? {
        didSet {
            guard image !== oldValue else { return }
            base.contents = image
            let faded = image.flatMap(Self.fade)
            blobs.forEach { $0.contents = faded }
        }
    }

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.masksToBounds = true
        layer?.addSublayer(stage)
        ([base] + blobs).forEach { stage.addSublayer($0) }
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        let size = bounds.size
        guard size != laidOut, size.width > 0, size.height > 0 else { return }
        laidOut = size
        let w = size.width, h = size.height
        let center = CGPoint(x: w / 2, y: h / 2)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        stage.frame = bounds

        let diagonal = hypot(w, h) * 1.1
        base.bounds = CGRect(x: 0, y: 0, width: diagonal, height: diagonal)
        base.position = center
        spin(base, duration: 72, clockwise: true)

        let side = max(w, h) * 0.9
        for (blob, motion) in zip(blobs, [(0.17, 0.0), (-0.13, 2.1), (0.11, 4.2)]) {
            let (speed, phase) = motion
            blob.bounds = CGRect(x: 0, y: 0, width: side, height: side)
            blob.position = center

            let move = CAKeyframeAnimation(keyPath: "position")
            move.values = (0...60).map { step -> NSValue in
                let a = phase + Double(step) / 60 * 2 * .pi * (speed > 0 ? 1 : -1)
                return NSValue(point: NSPoint(x: center.x + cos(a) * w * 0.35,
                                              y: center.y + sin(a) * h * 0.35))
            }
            move.duration = 2 * .pi / abs(speed)
            move.repeatCount = .infinity
            move.isRemovedOnCompletion = false
            blob.add(move, forKey: "move")
            spin(blob, duration: 4 / abs(speed), clockwise: speed > 0)
        }
        CATransaction.commit()
    }

    private func spin(_ layer: CALayer, duration: Double, clockwise: Bool) {
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.fromValue = 0
        animation.toValue = (clockwise ? -2.0 : 2.0) * .pi
        animation.duration = duration
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        layer.add(animation, forKey: "spin")
    }

    func setPlaying(_ playing: Bool) {
        if !playing, stage.speed != 0 {
            let time = stage.convertTime(CACurrentMediaTime(), from: nil)
            stage.speed = 0
            stage.timeOffset = time
        } else if playing, stage.speed == 0 {
            let paused = stage.timeOffset
            stage.speed = 1
            stage.timeOffset = 0
            stage.beginTime = 0
            stage.beginTime = stage.convertTime(CACurrentMediaTime(), from: nil) - paused
        }
    }

    private static func fade(_ image: CGImage) -> CGImage? {
        let w = image.width, h = image.height
        let space = CGColorSpaceCreateDeviceRGB()
        let colors = [CGColor(red: 0, green: 0, blue: 0, alpha: 1),
                      CGColor(red: 0, green: 0, blue: 0, alpha: 0)] as CFArray
        guard let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let gradient = CGGradient(colorsSpace: space, colors: colors, locations: nil) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        context.setBlendMode(.destinationIn)
        let center = CGPoint(x: w / 2, y: h / 2)
        context.drawRadialGradient(gradient, startCenter: center, startRadius: 0,
                                   endCenter: center, endRadius: CGFloat(min(w, h)) / 2,
                                   options: .drawsAfterEndLocation)
        return context.makeImage()
    }
}
