// Renders the Fix Lese logo. Usage: swift scripts/make-icon.swift <out-dir>
// Writes logo.png (1024px) and AppIcon.icns into <out-dir>.
import SwiftUI
import AppKit

struct Sparkle: Shape { // 4-point star
    func path(in r: CGRect) -> Path {
        let c = CGPoint(x: r.midX, y: r.midY), w = r.width / 2, h = r.height / 2, k: CGFloat = 0.16
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - h))
        p.addQuadCurve(to: CGPoint(x: c.x + w, y: c.y), control: CGPoint(x: c.x + w * k, y: c.y - h * k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + h), control: CGPoint(x: c.x + w * k, y: c.y + h * k))
        p.addQuadCurve(to: CGPoint(x: c.x - w, y: c.y), control: CGPoint(x: c.x - w * k, y: c.y + h * k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - h), control: CGPoint(x: c.x - w * k, y: c.y - h * k))
        return p
    }
}

func rgb(_ h: UInt32) -> Color {
    Color(.sRGB, red: Double(h >> 16 & 0xFF) / 255, green: Double(h >> 8 & 0xFF) / 255, blue: Double(h & 0xFF) / 255)
}
let ink = rgb(0x121212)

struct Card: Shape { // Tessera's 500 × 500 card, with the corner cut out for the round button
    func path(in r: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
        var s = Path()
        s.move(to: p(96, 0))
        s.addLine(to: p(250, 0)); s.addQuadCurve(to: p(310, 60), control: p(310, 0))
        s.addLine(to: p(310, 118)); s.addQuadCurve(to: p(382, 190), control: p(310, 190))
        s.addLine(to: p(440, 190)); s.addQuadCurve(to: p(500, 250), control: p(500, 190))
        s.addLine(to: p(500, 404)); s.addQuadCurve(to: p(404, 500), control: p(500, 500))
        s.addLine(to: p(96, 500)); s.addQuadCurve(to: p(0, 404), control: p(0, 500))
        s.addLine(to: p(0, 96)); s.addQuadCurve(to: p(96, 0), control: p(0, 0))
        return s
    }
}

struct LetterF: Shape { // centre lines, stroked with round ends like lines of text
    func path(in r: CGRect) -> Path {
        var s = Path()
        s.move(to: CGPoint(x: 215, y: 125)); s.addLine(to: CGPoint(x: 130, y: 125)); s.addLine(to: CGPoint(x: 130, y: 385))
        s.move(to: CGPoint(x: 130, y: 255)); s.addLine(to: CGPoint(x: 330, y: 255))
        return s
    }
}

struct Logo: View {
    var body: some View {
        ZStack {
            // Plate on Apple's 824/1024 icon grid
            RoundedRectangle(cornerRadius: 186, style: .continuous)
                .fill(LinearGradient(colors: [rgb(0x3D74FF), rgb(0x1450F0)], startPoint: .top, endPoint: .bottom))
                .frame(width: 824, height: 824)
                .shadow(color: .black.opacity(0.25), radius: 18, y: 10)

            ZStack {
                Card().fill(.white)
                LetterF().stroke(ink, style: StrokeStyle(lineWidth: 64, lineCap: .round, lineJoin: .round))
                Circle().fill(rgb(0xD4F33C)).frame(width: 164, height: 164).position(x: 420, y: 80)
                Sparkle().fill(ink).frame(width: 108, height: 108).position(x: 420, y: 80)
            }
            .frame(width: 500, height: 500)
            .compositingGroup()
            .shadow(color: .black.opacity(0.25), radius: 18, y: 10)
        }
        .frame(width: 1024, height: 1024)
    }
}

@MainActor func png(_ size: Int) -> Data {
    let r = ImageRenderer(content: Logo().scaleEffect(CGFloat(size) / 1024).frame(width: CGFloat(size), height: CGFloat(size)))
    r.scale = 1
    return NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!
}

MainActor.assumeIsolated {
    let out = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ".")
    let fm = FileManager.default
    try! png(1024).write(to: out.appendingPathComponent("logo.png"))

    let set = fm.temporaryDirectory.appendingPathComponent("AppIcon.iconset")
    try? fm.removeItem(at: set)
    try! fm.createDirectory(at: set, withIntermediateDirectories: true)
    for s in [16, 32, 128, 256, 512] {
        try! png(s).write(to: set.appendingPathComponent("icon_\(s)x\(s).png"))
        try! png(s * 2).write(to: set.appendingPathComponent("icon_\(s)x\(s)@2x.png"))
    }
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
    p.arguments = ["-c", "icns", set.path, "-o", out.appendingPathComponent("AppIcon.icns").path]
    try! p.run(); p.waitUntilExit()
}
