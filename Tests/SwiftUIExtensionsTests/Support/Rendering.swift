import CoreGraphics
import SwiftUI

/// The pixels of a view rendered at scale 1, or `nil` when it has no size.
struct Rendering {
    let width: Int
    let height: Int
    private let pixels: [UInt8]

    @MainActor
    init?(_ view: some View) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        guard let image = renderer.cgImage,
              let space = CGColorSpace(name: CGColorSpace.sRGB)
        else { return nil }
        width = image.width
        height = image.height
        var buffer = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let drawn = buffer.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(
                data: bytes.baseAddress,
                width: image.width,
                height: image.height,
                bitsPerComponent: 8,
                bytesPerRow: image.width * 4,
                space: space,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return true
        }
        guard drawn else { return nil }
        pixels = buffer
    }

    func color(x: Int, y: Int) -> Pixel {
        let start = (y * width + x) * 4
        let (red, green, blue, alpha) = (pixels[start], pixels[start + 1], pixels[start + 2], pixels[start + 3])
        if alpha < 128 { return .clear }
        if red > 128, blue < 128 { return .red }
        if blue > 128, red < 128 { return .blue }
        return .other(red, green, blue)
    }

    enum Pixel: Equatable {
        case clear, red, blue
        case other(UInt8, UInt8, UInt8)
    }
}
