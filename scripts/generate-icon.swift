// Editable icon artwork. Run `swift scripts/generate-icon.swift` from the repository root.
import AppKit
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let files = FileManager.default
let temporary = files.temporaryDirectory.appendingPathComponent("iphone-use-icon-\(UUID().uuidString)")
let iconset = temporary.appendingPathComponent("AppIcon.iconset")
try files.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? files.removeItem(at: temporary) }

func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
    CGColor(
        srgbRed: CGFloat((hex >> 16) & 255) / 255,
        green: CGFloat((hex >> 8) & 255) / 255,
        blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func rounded(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ radius: CGFloat) -> CGPath {
    CGPath(
        roundedRect: CGRect(x: x, y: y, width: width, height: height),
        cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func gradient(_ context: CGContext, in path: CGPath, colors: [CGColor], from: CGPoint, to: CGPoint) {
    context.saveGState()
    context.addPath(path)
    context.clip()
    let blend = CGGradient(
        colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        colors: colors as CFArray, locations: nil)!
    context.drawLinearGradient(
        blend, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    context.restoreGState()
}

func artwork() -> CGImage {
    let context = CGContext(
        data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.translateBy(x: 0, y: 1024)
    context.scaleBy(x: 1, y: -1)
    context.setAllowsAntialiasing(true)

    let tile = rounded(83, 83, 858, 858, 202)
    gradient(context, in: tile, colors: [color(0xffffff), color(0xe6f5eb), color(0xdcecdf)],
             from: CGPoint(x: 190, y: 88), to: CGPoint(x: 712, y: 968))
    context.addPath(tile)
    context.setStrokeColor(color(0xffffff, alpha: 0.96))
    context.setLineWidth(10)
    context.strokePath()

    // A soft diamond with four rounded corners, tilted slightly counterclockwise.
    let lens = CGMutablePath()
    for degree in 0..<720 {
        let a = CGFloat(degree) * .pi / 360
        let radius = 332 + 39 * cos(4 * a + 0.6) - 3 * cos(8 * a + 1.2)
        let point = CGPoint(x: 512 + radius * cos(a), y: 509 + radius * sin(a))
        if degree == 0 { lens.move(to: point) } else { lens.addLine(to: point) }
    }
    lens.closeSubpath()
    context.saveGState()
    context.setShadow(offset: CGSize(width: 5, height: -13), blur: 26, color: color(0x1c7643, alpha: 0.32))
    context.addPath(lens)
    context.setFillColor(color(0x52cb8a))
    context.fillPath()
    context.restoreGState()
    gradient(context, in: lens, colors: [color(0xd4ff83), color(0x63eb87), color(0x08ba6b), color(0x008c64)],
             from: CGPoint(x: 365, y: 143), to: CGPoint(x: 570, y: 867))
    context.saveGState()
    context.addPath(lens)
    context.clip()
    let glow = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!,
        colors: [color(0x059a69, alpha: 0.97), color(0x18bb66, alpha: 0)] as CFArray, locations: nil)!
    context.drawRadialGradient(glow, startCenter: CGPoint(x: 551, y: 645), startRadius: 38,
                               endCenter: CGPoint(x: 550, y: 625), endRadius: 270, options: [])
    context.setLineJoin(.round)
    // A soft inner bevel with a crisp, narrow rim for the small Dock sizes.
    for n in stride(from: 105, through: 1, by: -1) {
        let alpha = pow(1 - CGFloat(n) / 110, 2) * 0.058
        context.addPath(lens)
        context.setLineWidth(CGFloat(n) * 2)
        context.setStrokeColor(color(0xf1fff5, alpha: alpha))
        context.strokePath()
    }
    for (width, shade) in [(24, 0xe8fff4), (16, 0xa1ecb7), (9, 0x379569)] {
        context.addPath(lens)
        context.setLineWidth(CGFloat(width))
        context.setStrokeColor(color(UInt32(shade), alpha: 0.72))
        context.strokePath()
    }
    context.restoreGState()

    // Concave tap cursor with a rounded fingertip.
    let cursor = CGMutablePath()
    cursor.move(to: CGPoint(x: 375, y: 470))
    cursor.addCurve(to: CGPoint(x: 465, y: 385), control1: CGPoint(x: 349, y: 406), control2: CGPoint(x: 402, y: 358))
    cursor.addLine(to: CGPoint(x: 638, y: 454))
    cursor.addCurve(to: CGPoint(x: 629, y: 574), control1: CGPoint(x: 700, y: 479), control2: CGPoint(x: 696, y: 550))
    cursor.addLine(to: CGPoint(x: 582, y: 588))
    cursor.addQuadCurve(to: CGPoint(x: 559, y: 611), control: CGPoint(x: 564, y: 591))
    cursor.addLine(to: CGPoint(x: 546, y: 650))
    cursor.addCurve(to: CGPoint(x: 431, y: 637), control1: CGPoint(x: 525, y: 719), control2: CGPoint(x: 450, y: 696))
    cursor.closeSubpath()
    gradient(context, in: cursor, colors: [color(0x065b38), color(0x013428), color(0x001d1a)],
             from: CGPoint(x: 430, y: 374), to: CGPoint(x: 558, y: 682))
    return context.makeImage()!
}

// Downsample the same artwork so shadows and bevels keep their proportions at every size.
let master = artwork()
func image(size: Int) -> CGImage {
    if size == master.width { return master }
    let context = CGContext(
        data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
        space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.interpolationQuality = .high
    context.draw(master, in: CGRect(x: 0, y: 0, width: size, height: size))
    return context.makeImage()!
}

func writePNG(_ image: CGImage, to url: URL) throws {
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else {
        throw CocoaError(.fileWriteUnknown)
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { throw CocoaError(.fileWriteUnknown) }
}

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 2 ? "@2x" : ""
        try writePNG(
            image(size: points * scale), to: iconset.appendingPathComponent("icon_\(points)x\(points)\(suffix).png"))
    }
}

let preview = root.appendingPathComponent("Resources/AppIcon.png")
try writePNG(image(size: 1024), to: preview)
let resourceDirectory = root.appendingPathComponent("Sources/iPhoneUse/Resources")
try files.createDirectory(at: resourceDirectory, withIntermediateDirectories: true)
let icon = resourceDirectory.appendingPathComponent("AppIcon.icns")
let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["--convert", "icns", "--output", icon.path, iconset.path]
try process.run()
process.waitUntilExit()
guard process.terminationStatus == 0 else { exit(process.terminationStatus) }
print("Generated \(preview.path) and \(icon.path)")
