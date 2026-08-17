import AppKit
import SwiftUI

enum LocalhostntIcon {
    static let menuBarImage: NSImage = {
        let image = swordGlyphImage(size: 18)
        image.isTemplate = true
        return image
    }()

    static func swordGlyphImage(size: CGFloat) -> NSImage {
        NSImage(size: NSSize(width: size, height: size), flipped: false) { _ in
            let scale = size / 18
            NSColor.black.setFill()
            NSColor.black.setStroke()

            // A solid tapered blade stays crisp as a monochrome 18-point template image.
            let blade = NSBezierPath()
            blade.move(to: point(5.55, 6.55, scale: scale))
            blade.line(to: point(14.35, 15.35, scale: scale))
            blade.line(to: point(16.25, 16.25, scale: scale))
            blade.line(to: point(15.35, 14.35, scale: scale))
            blade.line(to: point(6.55, 5.55, scale: scale))
            blade.close()
            blade.fill()

            let guardPath = NSBezierPath()
            guardPath.move(to: point(3.65, 7.85, scale: scale))
            guardPath.line(to: point(7.85, 3.65, scale: scale))
            guardPath.lineWidth = 1.65 * scale
            guardPath.lineCapStyle = .round
            guardPath.stroke()

            let grip = NSBezierPath()
            grip.move(to: point(5.1, 5.1, scale: scale))
            grip.line(to: point(2.6, 2.6, scale: scale))
            grip.lineWidth = 2.05 * scale
            grip.lineCapStyle = .round
            grip.stroke()

            NSBezierPath(
                ovalIn: NSRect(
                    x: 1.45 * scale,
                    y: 1.45 * scale,
                    width: 2.3 * scale,
                    height: 2.3 * scale
                )
            ).fill()
            return true
        }
    }

    private static func point(_ x: CGFloat, _ y: CGFloat, scale: CGFloat) -> NSPoint {
        NSPoint(x: x * scale, y: y * scale)
    }
}

struct LocalhostntLogo: View {
    var size: CGFloat = 38

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(red: 1, green: 0.47, blue: 0.16),
                                 Color(red: 0.92, green: 0.19, blue: 0.16)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .orange.opacity(0.22), radius: 5, y: 2)

            Image(nsImage: LocalhostntIcon.swordGlyphImage(size: size * 0.62))
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.62, height: size * 0.62)
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
