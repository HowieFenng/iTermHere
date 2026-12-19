import AppKit
import Foundation

let ink = NSColor(calibratedRed: 0.14, green: 0.14, blue: 0.15, alpha: 1.0)
let plate = NSColor(calibratedRed: 0.96, green: 0.96, blue: 0.97, alpha: 1.0)

func bitmap(pixelSize: Int) -> NSBitmapImageRep {
    let size = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Unable to create bitmap")
    }
    rep.size = NSSize(width: size, height: size)
    return rep
}

func writePNG(_ rep: NSBitmapImageRep, to path: String) {
    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("Unable to encode PNG: \(path)")
    }
    do {
        try data.write(to: URL(fileURLWithPath: path))
    } catch {
        fatalError("Unable to write \(path): \(error)")
    }
}

func drawIcon(pixelSize: Int) -> NSBitmapImageRep {
    let size = CGFloat(pixelSize)
    let rep = bitmap(pixelSize: pixelSize)

    NSGraphicsContext.saveGraphicsState()
    guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else {
        fatalError("Unable to create graphics context")
    }
    NSGraphicsContext.current = ctx
    ctx.imageInterpolation = .high
    ctx.shouldAntialias = true

    // Fill the canvas. macOS will clip this to a rounded rect; transparent edges would be filled with the default gray background.
    plate.setFill()
    NSBezierPath(rect: NSRect(x: 0, y: 0, width: size, height: size)).fill()

    ink.setStroke()
    ink.setFill()

    let stroke: CGFloat
    if pixelSize <= 16 {
        stroke = 1.35
    } else if pixelSize <= 32 {
        stroke = 1.7
    } else {
        stroke = max(1.8, size * 0.038)
    }

    let padX = size * 0.20
    let padY = size * 0.25
    let window = NSRect(x: padX, y: padY, width: size - padX * 2, height: size - padY * 2)
    let radius = size * 0.08

    let outline = NSBezierPath(
        roundedRect: window.insetBy(dx: stroke / 2, dy: stroke / 2),
        xRadius: radius,
        yRadius: radius
    )
    outline.lineWidth = stroke
    outline.lineJoinStyle = .round
    outline.stroke()

    let showTitleBar = pixelSize >= 32
    var contentTop = window.maxY - stroke
    if showTitleBar {
        let barY = window.maxY - window.height * 0.24
        let bar = NSBezierPath()
        bar.move(to: NSPoint(x: window.minX + stroke * 0.55, y: barY))
        bar.line(to: NSPoint(x: window.maxX - stroke * 0.55, y: barY))
        bar.lineWidth = max(1.15, stroke * 0.82)
        bar.lineCapStyle = .butt
        bar.stroke()
        contentTop = barY
    }

    let contentBottom = window.minY + stroke
    let midY = (contentBottom + contentTop) / 2
    let chevronH = (contentTop - contentBottom) * 0.28
    let chevronLeft = window.minX + window.width * 0.20
    let chevronRight = window.minX + window.width * 0.40

    let chevron = NSBezierPath()
    chevron.move(to: NSPoint(x: chevronLeft, y: midY + chevronH))
    chevron.line(to: NSPoint(x: chevronRight, y: midY))
    chevron.line(to: NSPoint(x: chevronLeft, y: midY - chevronH))
    chevron.lineWidth = stroke
    chevron.lineCapStyle = .round
    chevron.lineJoinStyle = .round
    chevron.stroke()

    let cursor = NSBezierPath()
    cursor.move(to: NSPoint(x: window.minX + window.width * 0.48, y: midY - chevronH * 0.62))
    cursor.line(to: NSPoint(x: window.minX + window.width * 0.72, y: midY - chevronH * 0.62))
    cursor.lineWidth = stroke
    cursor.lineCapStyle = .round
    cursor.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep
}

let root = URL(fileURLWithPath: CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : FileManager.default.currentDirectoryPath)
let resources = root.appendingPathComponent("Resources")
let iconset = resources.appendingPathComponent("AppIcon.iconset")

try! FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
if FileManager.default.fileExists(atPath: iconset.path) {
    try! FileManager.default.removeItem(at: iconset)
}
try! FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

let entries: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

for (name, px) in entries {
    writePNG(drawIcon(pixelSize: px), to: iconset.appendingPathComponent(name).path)
}

writePNG(drawIcon(pixelSize: 1024), to: resources.appendingPathComponent("AppIcon.png").path)
print("Generated icon assets: \(iconset.path)")
