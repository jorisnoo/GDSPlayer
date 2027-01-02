// Run with swift scripts/app-store-images.swift from the project root.
// The Mac captures include a plain desktop for native menu vibrancy. Positions
// below are in points, from the top left of the 1440 × 900 layout.
import AppKit
import ImageIO
import UniformTypeIdentifiers

let base = URL(fileURLWithPath: "docs/screenshots", isDirectory: true)
let ink = NSColor(white: 0.065, alpha: 1)
let paper = NSColor.white
let coral = NSColor(srgbRed: 246/255, green: 106/255, blue: 100/255, alpha: 1)
let width: CGFloat = 1440
let height: CGFloat = 900

func image(_ file: String) -> NSImage {
    guard let result = NSImage(contentsOf: base.appendingPathComponent("\(file).png")) else {
        fatalError("Missing \(file).png")
    }
    return result
}

func rect(_ x: CGFloat, _ top: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
    CGRect(x: x, y: height - top - h, width: w, height: h)
}

func label(_ text: String, _ x: CGFloat, _ top: CGFloat, _ size: CGFloat, bold: Bool = true, color: NSColor = ink) {
    let font = NSFont(name: bold ? "HelveticaNeue-Bold" : "HelveticaNeue", size: size)!
    let line = NSAttributedString(string: text, attributes: [
        .font: font, .foregroundColor: color, .kern: size * (bold ? -0.052 : -0.025)
    ])
    line.draw(at: CGPoint(x: x, y: height - top - line.size().height))
}

func record(_ x: CGFloat, _ top: CGFloat, _ diameter: CGFloat) {
    // Draw the icon's flat geometry in its original 752-point disc coordinates.
    let disc = rect(x, top, diameter, diameter)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    let transform = NSAffineTransform()
    transform.translateX(by: disc.midX, yBy: disc.midY)
    transform.scale(by: diameter / 752)
    transform.concat()

    func circle(_ size: CGFloat) -> NSBezierPath {
        NSBezierPath(ovalIn: CGRect(x: -size / 2, y: -size / 2, width: size, height: size))
    }
    coral.setFill()
    circle(752).fill()
    let label = circle(342)
    paper.setFill()
    label.fill()

    // Match the angle, width and offset of the stripes in AppIcon.icon's second layer.
    ink.setFill()
    NSGraphicsContext.saveGraphicsState()
    label.addClip()
    let stripes = NSAffineTransform()
    stripes.rotate(byDegrees: -42.5)
    stripes.concat()
    for index in -3...2 {
        CGRect(x: 10 + index * 66, y: -171, width: 33, height: 342).fill()
    }
    NSGraphicsContext.restoreGraphicsState()
    circle(118).fill()

    let play = NSBezierPath()
    play.move(to: CGPoint(x: -18, y: 24))
    play.line(to: CGPoint(x: 24, y: 0))
    play.line(to: CGPoint(x: -18, y: -24))
    play.close()
    paper.setFill()
    play.fill()
}

func menu(_ name: String, _ x: CGFloat, _ top: CGFloat, _ scale: CGFloat, crop: CGRect) {
    let capture = image("app-store/mac/\(name)")
    capture.size = CGSize(width: 1250, height: 690)
    let box = rect(x, top, crop.width * scale, crop.height * scale)
    let frame = NSBezierPath(roundedRect: box, xRadius: scale * 13, yRadius: scale * 13)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.27)
    shadow.shadowOffset = CGSize(width: 0, height: -scale * 10)
    shadow.shadowBlurRadius = scale * 28
    shadow.set()
    ink.setFill()
    frame.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState()
    frame.addClip()
    let source = CGRect(x: crop.minX, y: capture.size.height - crop.maxY, width: crop.width, height: crop.height)
    capture.draw(in: box, from: source, operation: .sourceOver, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()
}

func status(_ x: CGFloat, _ y: CGFloat, _ scale: CGFloat) {
    let frame = rect(x, y, 34 * scale, 23 * scale)
    ink.setFill()
    NSBezierPath(roundedRect: frame, xRadius: frame.height / 2, yRadius: frame.height / 2).fill()
    image("app-store/mac/status").draw(in: frame.insetBy(dx: 1.5 * scale, dy: 0.5 * scale))
}

func render(_ name: String, background: NSColor = paper, content: () -> Void) {
    let context = CGContext(data: nil, width: 2880, height: 1800, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.scaleBy(x: 2, y: 2)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    NSGraphicsContext.current!.imageInterpolation = .high
    background.setFill()
    rect(0, 0, width, height).fill()
    content()
    NSGraphicsContext.restoreGraphicsState()
    let file = base.appendingPathComponent("app-store-images/mac/\(name).png")
    try! FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    let output = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(output, context.makeImage()!, nil)
    precondition(CGImageDestinationFinalize(output))
}

render("01-live") {
    record(-67, 395, 750)
    label("GDS.FM", 60, 42, 187)
    label("Live radio from Zürich.", 72, 256, 46, bold: false)
    label("Right in your menu bar.", 72, 307, 46, bold: false)
    menu("playing", 820, 199, 2.15, crop: CGRect(x: 150, y: 105, width: 241, height: 246))
    status(820, 130, 2.15)
}

render("02-track", background: ink) {
    record(660, -520, 1940)
    label("What’s", 61, 150, 138, color: paper)
    label("playing?", 61, 281, 138, color: paper)
    label("Click a track to find it on", 70, 493, 39, bold: false, color: paper)
    label("Apple Music, Spotify or Tidal.", 70, 540, 39, bold: false, color: paper)
    menu("track", 798, 180, 2.15, crop: CGRect(x: 150, y: 162, width: 241, height: 246))
}

render("03-settings") {
    record(-244, 300, 992)
    menu("settings", 122, 80, 1.8, crop: CGRect(x: 150, y: 92, width: 241, height: 246))
    menu("settings", 122 + 236 * 1.8, 80 + 153 * 1.8, 1.8, crop: CGRect(x: 386, y: 245, width: 211, height: 235))
    label("One click.", 620, 67, 129)
    label("Choose whether a click pauses", 630, 217, 39, bold: false)
    label("the radio or opens the menu.", 630, 261, 39, bold: false)
}
