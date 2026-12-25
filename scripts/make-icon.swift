// Renders the Fix Lese logo. Usage: swift scripts/make-icon.swift <out-dir>
// Writes logo.png (1024px) and AppIcon.icns into <out-dir>.
import SwiftUI
import AppKit

struct Sparkle: Shape { // 4-point star
    func path(in r: CGRect) -> Path {
        let c = CGPoint(x: r.midX, y: r.midY), w = r.width / 2, h = r.height / 2, k: CGFloat = 0.18
        var p = Path()
        p.move(to: CGPoint(x: c.x, y: c.y - h))
        p.addQuadCurve(to: CGPoint(x: c.x + w, y: c.y), control: CGPoint(x: c.x + w * k, y: c.y - h * k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y + h), control: CGPoint(x: c.x + w * k, y: c.y + h * k))
        p.addQuadCurve(to: CGPoint(x: c.x - w, y: c.y), control: CGPoint(x: c.x - w * k, y: c.y + h * k))
        p.addQuadCurve(to: CGPoint(x: c.x, y: c.y - h), control: CGPoint(x: c.x - w * k, y: c.y - h * k))
        return p
    }
}

struct Logo: View {
    var body: some View {
        ZStack {
            // Squircle tile on Apple's 824/1024 icon grid
            RoundedRectangle(cornerRadius: 186, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.31, green: 0.55, blue: 1.0),
                                              Color(red: 0.48, green: 0.36, blue: 0.96),
                                              Color(red: 0.94, green: 0.38, blue: 0.57)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 186, style: .continuous)
                    .fill(LinearGradient(colors: [.white.opacity(0.28), .clear], startPoint: .top, endPoint: .center)))
                .overlay(RoundedRectangle(cornerRadius: 186, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 4))
                .frame(width: 824, height: 824)
                .shadow(color: .black.opacity(0.25), radius: 20, y: 12)

            // Wand
            ZStack(alignment: .top) {
                Capsule().fill(.white).frame(width: 74, height: 520)
                Capsule().fill(Color(red: 1.0, green: 0.78, blue: 0.36)).frame(width: 74, height: 120)
            }
            .rotationEffect(.degrees(45))
            .offset(x: 30, y: 40)
            .shadow(color: .black.opacity(0.18), radius: 10, y: 6)

            // Sparkles
            Sparkle().fill(.white).frame(width: 190, height: 190).offset(x: -170, y: -185)
            Sparkle().fill(.white.opacity(0.9)).frame(width: 100, height: 100).offset(x: 60, y: -255)
            Sparkle().fill(.white.opacity(0.85)).frame(width: 84, height: 84).offset(x: -255, y: 40)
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
