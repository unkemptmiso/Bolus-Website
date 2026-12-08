import AppKit
import CoreText
import Quartz

let root = URL(fileURLWithPath: "/Users/nirmal/Desktop/AI Projects/Bolus Website")
let output = root.appendingPathComponent("App Store Header and Search/2026-11-16")
let fm = FileManager.default
for dir in ["exports", "masters", "review"] {
    try fm.createDirectory(at: output.appendingPathComponent(dir), withIntermediateDirectories: true)
}
for name in ["SF-Pro-Display-Bold.otf", "SF-Pro-Display-Regular.otf", "SF-Pro-Display-Medium.otf"] {
    let url = URL(fileURLWithPath: "/Library/Fonts/" + name)
    precondition(CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil))
}

func color(_ value: String, _ alpha: CGFloat = 1) -> NSColor {
    let n = UInt32(value, radix: 16)!
    return NSColor(srgbRed: CGFloat((n >> 16) & 255) / 255, green: CGFloat((n >> 8) & 255) / 255,
                   blue: CGFloat(n & 255) / 255, alpha: alpha)
}
let black = color("08060E"), white = NSColor.white, blue = color("007AFF")
var cache: [String: NSImage] = [:]
func asset(_ path: String) -> NSImage {
    if let image = cache[path] { return image }
    let image = NSImage(contentsOf: root.appendingPathComponent(path))!
    cache[path] = image
    return image
}
func font(_ size: CGFloat, _ bold: Bool = true) -> NSFont {
    NSFont(name: bold ? "SFProDisplay-Bold" : "SFProDisplay-Regular", size: size)!
}
func text(_ s: String, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat,
          _ c: NSColor = .black, _ bold: Bool = true, _ tracking: CGFloat? = nil) -> CGRect {
    let attrs: [NSAttributedString.Key: Any] = [.font: font(size, bold), .foregroundColor: c,
                                              .kern: tracking ?? (bold ? -size * 0.028 : 0)]
    let str = NSAttributedString(string: s, attributes: attrs)
    str.draw(at: NSPoint(x: x, y: y))
    return CGRect(origin: CGPoint(x: x, y: y), size: str.size())
}
func fill(_ r: CGRect, _ c: NSColor, _ radius: CGFloat = 0) {
    c.setFill()
    NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius).fill()
}
func stroke(_ r: CGRect, _ c: NSColor, _ width: CGFloat, _ radius: CGFloat = 0) {
    c.setStroke()
    let p = NSBezierPath(roundedRect: r, xRadius: radius, yRadius: radius)
    p.lineWidth = width; p.stroke()
}
func placed(_ path: String, _ r: CGRect, _ angle: CGFloat = 0, _ opacity: CGFloat = 1,
            shadow: CGFloat = 0, outlined: Bool = false) {
    NSGraphicsContext.saveGraphicsState()
    let t = NSAffineTransform()
    t.translateX(by: r.midX, yBy: r.midY); t.rotate(byDegrees: angle)
    t.translateX(by: -r.midX, yBy: -r.midY); t.concat()
    if shadow > 0 {
        let sh = NSShadow(); sh.shadowColor = color("111827", 0.16 * opacity)
        sh.shadowBlurRadius = shadow; sh.shadowOffset = NSSize(width: 0, height: -shadow * 0.28); sh.set()
    }
    asset(path).draw(in: r, from: .zero, operation: .sourceOver, fraction: opacity,
                     respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
    if outlined {
        let sh = NSShadow(); sh.shadowColor = .clear; sh.set()
        stroke(r.insetBy(dx: -3, dy: -3), blue, 7, 12)
    }
    NSGraphicsContext.restoreGraphicsState()
}
let paper = "Assets/Crumpled Sample Record.png"
let tablet = "Screenshots for Website/Hero Page/Ipad Landscape Timeline Hero Page Dark Mode.png"
let phone = "App Store Previews/iPhone/iphone light mode.png"
let record1 = "App Store Previews/Sample Record PNG/Page 1 .png"
let record2 = "App Store Previews/Sample Record PNG/Page 2.png"
let record3 = "App Store Previews/Sample Record PNG/Page 3.png"
let ratioRecord: CGFloat = 7016.0 / 4958.0
let ratioPhone: CGFloat = 3112.0 / 1522.0
let ratioTablet: CGFloat = 867.0 / 1217.0

struct Art {
    let name: String
    let width: Int
    let height: Int
    let safe: CGRect
    let draw: () -> [CGRect]
}
let headerSafe = CGRect(x: 1097, y: 493, width: 1646, height: 661)
let searchSafe = CGRect(x: 836, y: 765, width: 2168, height: 1030)
let arts: [Art] = [
    Art(name: "direction-1-ditch-paper-header", width: 3840, height: 1646, safe: headerSafe) {
        fill(CGRect(x: 0, y: 0, width: 3840, height: 1646), black)
        let g = NSGradient(starting: color("171425"), ending: black)!
        g.draw(fromCenter: NSPoint(x: 2290, y: 800), radius: 0,
               toCenter: NSPoint(x: 2290, y: 800), radius: 1300, options: [])
        NSGraphicsContext.saveGraphicsState()
        let t = NSAffineTransform(); t.translateX(by: 730, yBy: 750); t.rotate(byDegrees: -9); t.translateX(by: -730, yBy: -750); t.concat()
        fill(CGRect(x: 477, y: 356, width: 550, height: 733), color("C9C5BA"), 3)
        fill(CGRect(x: 491, y: 336, width: 550, height: 733), color("E4E0D5"), 3)
        placed(paper, CGRect(x: 505, y: 316, width: 550, height: 550 * 1447 / 1087), shadow: 25)
        NSGraphicsContext.restoreGraphicsState()
        let a = text("Ditch", 1130, 565, 190, white)
        let b = text("Paper.", 1130, 755, 190, white)
        let c = text("Anesthesia records.", 1140, 1003, 43, color("D5D3DE"), false)
        let d = text("Without paper.", 1140, 1057, 43, color("D5D3DE"), false)
        let device = CGRect(x: 1830, y: 500, width: 900, height: 900 * ratioTablet)
        placed(tablet, device, shadow: 42)
        return [a, b, c, d, device]
    },
    Art(name: "direction-1-ditch-paper-search", width: 3840, height: 2560, safe: searchSafe) {
        fill(CGRect(x: 0, y: 0, width: 3840, height: 2560), white)
        let a = text("Anesthesia", 900, 850, 164)
        let b = text("records.", 900, 1025, 164)
        let c = text("Without paper.", 900, 1234, 148)
        let page = CGRect(x: 2480, y: 828, width: 480, height: 480 * ratioRecord)
        placed(record3, page, shadow: 40, outlined: true)
        let device = CGRect(x: 2010, y: 1055, width: 920, height: 920 * ratioTablet)
        placed(tablet, device, shadow: 42)
        return [a, b, c, page, device]
    },
    Art(name: "direction-3-clean-records-header", width: 3840, height: 1646, safe: headerSafe) {
        fill(CGRect(x: 0, y: 0, width: 3840, height: 1646), white)
        let a = text("Clean.", 1130, 535, 130)
        let b = text("Legible.", 1130, 675, 130)
        let c = text("Defensible.", 1130, 815, 130)
        let d = text("Anesthesia records.", 1140, 1010, 43, color("55555B"), false)
        placed(record2, CGRect(x: 1955, y: 584, width: 390, height: 390 * ratioRecord), shadow: 24)
        placed(record1, CGRect(x: 2100, y: 549, width: 420, height: 420 * ratioRecord), shadow: 25)
        let page = CGRect(x: 2255, y: 505, width: 445, height: 445 * ratioRecord)
        placed(record3, page, shadow: 35, outlined: true)
        return [a, b, c, d, page]
    },
    Art(name: "direction-3-clean-records-search", width: 3840, height: 2560, safe: searchSafe) {
        fill(CGRect(x: 0, y: 0, width: 3840, height: 2560), white)
        let a = text("Paperless", 900, 837, 164)
        let b = text("anesthesia", 900, 1015, 164)
        let c = text("charting.", 900, 1193, 164)
        let d = text("Clean. Legible. Defensible.", 910, 1468, 43, color("55555B"), false)
        placed(record1, CGRect(x: 2335, y: 877, width: 590, height: 590 * ratioRecord), shadow: 26)
        let page = CGRect(x: 2390, y: 821, width: 600, height: 600 * ratioRecord)
        placed(record3, page, shadow: 38, outlined: true)
        let device = CGRect(x: 2020, y: 934, width: 405, height: 405 * ratioPhone)
        placed(phone, device, shadow: 34)
        return [a, b, c, d, page, device]
    }
]

func withBitmap(_ width: Int, _ height: Int, _ body: () -> Void) -> NSBitmapImageRep {
    let cg = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                       bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                       bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    NSGraphicsContext.saveGraphicsState()
    cg.translateBy(x: 0, y: CGFloat(height))
    cg.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
    body()
    NSGraphicsContext.restoreGraphicsState()
    return NSBitmapImageRep(cgImage: cg.makeImage()!)
}
func savePNG(_ bitmap: NSBitmapImageRep, _ name: String) {
    try! bitmap.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(name))
}
var checks: [[String: Any]] = []
for art in arts {
    var bounds: [CGRect] = []
    let bitmap = withBitmap(art.width, art.height) { bounds = art.draw() }
    for r in bounds { precondition(art.safe.contains(r), "Critical element outside safe area in \(art.name): \(r)") }
    savePNG(bitmap, "exports/" + art.name + ".png")
    var box = CGRect(x: 0, y: 0, width: art.width, height: art.height)
    let pdfURL = output.appendingPathComponent("masters/" + art.name + ".pdf")
    let pdf = CGContext(pdfURL as CFURL, mediaBox: &box, nil)!
    pdf.beginPDFPage(nil)
    NSGraphicsContext.saveGraphicsState()
    pdf.translateBy(x: 0, y: CGFloat(art.height)); pdf.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: pdf, flipped: true)
    NSBezierPath(rect: box).addClip()
    _ = art.draw()
    NSGraphicsContext.restoreGraphicsState()
    pdf.endPDFPage(); pdf.closePDF()
    checks.append(["name": art.name, "width": art.width, "height": art.height,
                   "alpha": false, "criticalElementsInsideSafeArea": bounds.count,
                   "safeArea": [art.safe.minX, art.safe.minY, art.safe.width, art.safe.height]])
    print("Rendered and geometry-checked \(art.name)")
}

func result(_ name: String) -> NSImage {
    NSImage(contentsOf: output.appendingPathComponent("exports/" + name + ".png"))!
}
func renderBoard(_ first: Int, _ direction: String, _ heading: String, _ subhead: String) {
    let bitmap = withBitmap(1800, 2270) {
        fill(CGRect(x: 0, y: 0, width: 1800, height: 2270), color("F0F0F2"))
        _ = text(direction, 100, 65, 27, color("007AFF"), true, 2)
        _ = text(heading, 100, 110, 62)
        _ = text(subhead, 103, 192, 28, color("65656C"), false)
        _ = text("PRODUCT PAGE HEADER", 100, 290, 21, color("65656C"), true, 1.6)
        let headerRect = CGRect(x: 100, y: 335, width: 1600, height: 1600 * 1646 / 3840)
        result(arts[first].name).draw(in: headerRect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
        stroke(headerRect, color("DEDEE3"), 1)
        _ = text("SEARCH RESULTS", 100, 1105, 21, color("65656C"), true, 1.6)
        let searchRect = CGRect(x: 100, y: 1150, width: 1600, height: 1600 * 2560 / 3840)
        result(arts[first + 1].name).draw(in: searchRect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
        stroke(searchRect, color("DEDEE3"), 1)
    }
    savePNG(bitmap, "review/" + arts[first].name.replacingOccurrences(of: "-header", with: "-pair") + ".png")
}
renderBoard(0, "DIRECTION 01", "Ditch Paper.", "The move from paper burden to a clear digital workflow.")
renderBoard(2, "DIRECTION 03", "Clean. Legible. Defensible.", "The finished record takes center stage.")

let proof = withBitmap(2000, 2450) {
    fill(CGRect(x: 0, y: 0, width: 2000, height: 2450), color("F0F0F2"))
    _ = text("Protected center", 100, 60, 66)
    _ = text("Exact Apple art safe areas. Review proof only; these are not device previews.", 104, 153, 28, color("65656C"), false)
    for (i, art) in arts.enumerated() {
        let y: CGFloat = 270 + CGFloat(i) * 530
        _ = text(i < 2 ? "01 / DITCH PAPER" : "03 / CLEAN RECORDS", 100, y, 21, color("007AFF"), true, 1.4)
        _ = text(art.height == 1646 ? "Header" : "Search results", 100, y + 34, 30)
        NSGraphicsContext.saveGraphicsState()
        let target = CGRect(x: 100, y: y + 91, width: 1800, height: 398)
        NSBezierPath(rect: target).addClip()
        let scale = min(target.width / art.safe.width, target.height / art.safe.height)
        let w = art.safe.width * scale, h = art.safe.height * scale
        let dx = target.midX - w / 2, dy = target.midY - h / 2
        fill(target, white)
        // Translate the complete original so its safe-area rectangle fits exactly in the proof.
        let dest = CGRect(x: dx - art.safe.minX * scale, y: dy - art.safe.minY * scale,
                          width: CGFloat(art.width) * scale, height: CGFloat(art.height) * scale)
        NSBezierPath(rect: CGRect(x: dx, y: dy, width: w, height: h)).addClip()
        result(art.name).draw(in: dest, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: [.interpolation: NSImageInterpolation.high])
        NSGraphicsContext.restoreGraphicsState()
    }
}
savePNG(proof, "review/protected-center-proof.png")
let data = try JSONSerialization.data(withJSONObject: checks, options: [.prettyPrinted, .sortedKeys])
try data.write(to: output.appendingPathComponent("sources/geometry-checks.json"))
print("All four artboards, PDF masters, pair boards, and protected-center proof exported.")
