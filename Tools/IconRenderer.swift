import AppKit

let output = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"
let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size)
image.lockFocus()

let rect = NSRect(origin: .zero, size: size)
let background = NSGradient(colors: [
    NSColor(calibratedRed: 0.04, green: 0.10, blue: 0.18, alpha: 1),
    NSColor(calibratedRed: 0.20, green: 0.12, blue: 0.38, alpha: 1)
])!
let rounded = NSBezierPath(roundedRect: rect.insetBy(dx: 48, dy: 48), xRadius: 210, yRadius: 210)
background.draw(in: rounded, angle: -45)

NSGraphicsContext.current?.saveGraphicsState()
rounded.addClip()
for index in 0..<7 {
    let diameter = CGFloat(620 - index * 72)
    let ring = NSBezierPath(ovalIn: NSRect(
        x: (1024 - diameter) / 2,
        y: (1024 - diameter) / 2,
        width: diameter,
        height: diameter
    ))
    ring.lineWidth = 13
    NSColor(calibratedRed: 0.10 + CGFloat(index) * 0.025, green: 0.72, blue: 0.95, alpha: 0.19).setStroke()
    ring.stroke()
}
NSGraphicsContext.current?.restoreGraphicsState()

let symbolConfig = NSImage.SymbolConfiguration(pointSize: 410, weight: .thin)
if let symbol = NSImage(systemSymbolName: "viewfinder.circle", accessibilityDescription: nil)?
    .withSymbolConfiguration(symbolConfig) {
    let symbolRect = NSRect(x: 307, y: 307, width: 410, height: 410)
    NSColor(calibratedRed: 0.45, green: 0.92, blue: 1.0, alpha: 1).set()
    symbol.draw(in: symbolRect)
}

let badge = NSBezierPath(roundedRect: NSRect(x: 592, y: 246, width: 186, height: 186), xRadius: 48, yRadius: 48)
NSColor(calibratedRed: 0.47, green: 0.30, blue: 0.96, alpha: 1).setFill()
badge.fill()
let letter = NSAttributedString(
    string: "MLX",
    attributes: [
        .font: NSFont.systemFont(ofSize: 52, weight: .heavy),
        .foregroundColor: NSColor.white
    ]
)
letter.draw(at: NSPoint(x: 626, y: 310))

image.unlockFocus()
guard let tiff = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("Could not render icon")
}
try png.write(to: URL(fileURLWithPath: output))
