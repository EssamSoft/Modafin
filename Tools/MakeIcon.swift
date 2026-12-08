// Modafin — Copyright (c) 2026 Essam (EssamSoft). MIT License.

import AppKit

let iconset = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)

func star(at center: CGPoint, radius: CGFloat) -> NSBezierPath {
    let path = NSBezierPath()
    path.move(to: CGPoint(x: center.x, y: center.y + radius))
    for point in [
        CGPoint(x: center.x + radius * 0.24, y: center.y + radius * 0.24),
        CGPoint(x: center.x + radius, y: center.y),
        CGPoint(x: center.x + radius * 0.24, y: center.y - radius * 0.24),
        CGPoint(x: center.x, y: center.y - radius),
        CGPoint(x: center.x - radius * 0.24, y: center.y - radius * 0.24),
        CGPoint(x: center.x - radius, y: center.y),
        CGPoint(x: center.x - radius * 0.24, y: center.y + radius * 0.24),
    ] {
        path.line(to: point)
    }
    path.close()
    return path
}

func render(size: Int) -> Data {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size,
                                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let context = NSGraphicsContext.current!.cgContext
    context.clear(CGRect(x: 0, y: 0, width: size, height: size))
    context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)

    let tile = NSBezierPath(roundedRect: CGRect(x: 64, y: 64, width: 896, height: 896),
                            xRadius: 200, yRadius: 200)
    let navy = NSColor(srgbRed: 0.07, green: 0.12, blue: 0.27, alpha: 1)
    let indigo = NSColor(srgbRed: 0.28, green: 0.32, blue: 0.65, alpha: 1)
    NSGradient(starting: navy, ending: indigo)?.draw(in: tile, angle: 65)
    NSColor.white.withAlphaComponent(0.15).setStroke()
    tile.lineWidth = 5
    tile.stroke()

    let crescent = NSBezierPath()
    crescent.move(to: CGPoint(x: 531, y: 784))
    crescent.curve(to: CGPoint(x: 736, y: 405),
                   controlPoint1: CGPoint(x: 443, y: 559), controlPoint2: CGPoint(x: 546, y: 399))
    crescent.curve(to: CGPoint(x: 778, y: 414),
                   controlPoint1: CGPoint(x: 755, y: 406), controlPoint2: CGPoint(x: 768, y: 413))
    crescent.curve(to: CGPoint(x: 522, y: 238),
                   controlPoint1: CGPoint(x: 732, y: 305), controlPoint2: CGPoint(x: 641, y: 238))
    crescent.curve(to: CGPoint(x: 248, y: 511),
                   controlPoint1: CGPoint(x: 371, y: 238), controlPoint2: CGPoint(x: 248, y: 360))
    crescent.curve(to: CGPoint(x: 531, y: 784),
                   controlPoint1: CGPoint(x: 248, y: 666), controlPoint2: CGPoint(x: 374, y: 786))
    crescent.close()
    NSColor(srgbRed: 0.86, green: 0.90, blue: 1, alpha: 1).setFill()
    crescent.fill()

    NSColor(srgbRed: 1, green: 0.84, blue: 0.55, alpha: 1).setFill()
    star(at: CGPoint(x: 705, y: 663), radius: 84).fill()
    star(at: CGPoint(x: 787, y: 539), radius: 35).fill()
    NSGraphicsContext.restoreGraphicsState()

    return bitmap.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 2 ? "@2x" : ""
        let name = "icon_\(size)x\(size)\(suffix).png"
        try render(size: size * scale).write(to: iconset.appendingPathComponent(name))
    }
}
