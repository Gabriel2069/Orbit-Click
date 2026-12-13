// Draws the app icon and writes Resources/AppIcon.icns. Run: swift scripts/make-icon.swift
import AppKit

let iconset = URL(fileURLWithPath: "build/AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

func render(_ pixels: Int) -> Data {
    let size = CGFloat(pixels)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    // Transparent compatibility icon: polished orbital glyph, no baked-in tile.
    guard let context = NSGraphicsContext.current?.cgContext else { fatalError("No drawing context") }
    context.translateBy(x: 0, y: size)
    context.scaleBy(x: 1, y: -1)
    let side = size * 0.77, origin = (size - side) / 2
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: origin + x * side, y: origin + y * side) }
    let mark = CGMutablePath()
    mark.move(to: p(0.50, 0.09))
    mark.addCurve(to: p(0.80, 0.39), control1: p(0.69, 0.09), control2: p(0.80, 0.20))
    mark.addLine(to: p(0.80, 0.60))
    mark.addCurve(to: p(0.50, 0.91), control1: p(0.80, 0.80), control2: p(0.68, 0.91))
    mark.addCurve(to: p(0.20, 0.60), control1: p(0.32, 0.91), control2: p(0.20, 0.80))
    mark.addLine(to: p(0.20, 0.39))
    mark.addCurve(to: p(0.50, 0.09), control1: p(0.20, 0.20), control2: p(0.31, 0.09))
    mark.closeSubpath()
    mark.move(to: p(0.23, 0.43))
    mark.addCurve(to: p(0.77, 0.39), control1: p(0.41, 0.48), control2: p(0.63, 0.46))
    mark.move(to: p(0.50, 0.19))
    mark.addLine(to: p(0.50, 0.36))
    context.addPath(mark)
    context.setLineWidth(side * 0.103)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    context.replacePathWithStrokedPath()
    context.clip()
    let colors = [NSColor(red: 0.66, green: 0.82, blue: 1, alpha: 1).cgColor,
                  NSColor(red: 0.24, green: 0.39, blue: 0.65, alpha: 1).cgColor] as CFArray
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
    context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size, y: size), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

for points in [16, 32, 128, 256, 512] {
    try! render(points).write(to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try! render(points * 2).write(to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
