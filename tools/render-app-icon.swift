// Original geometric artwork. ChatGPT, Dec 23, 2026.
// Run: swift tools/render-app-icon.swift
import AppKit

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let assets = root.appendingPathComponent("LastRestartApp/Assets.xcassets")
let icons = assets.appendingPathComponent("AppIcon.appiconset")
func render(_ size: Int, to name: String) throws {
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
        bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    context.setFillColor(NSColor(srgbRed: 0.055, green: 0.36, blue: 0.84, alpha: 1).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    context.setStrokeColor(NSColor.white.cgColor)
    context.setLineWidth(88)
    context.setLineCap(.round)
    context.addArc(center: CGPoint(x: 512, y: 488), radius: 264,
        startAngle: .pi / 4, endAngle: -3 * .pi / 2, clockwise: true)
    context.strokePath()
    context.setFillColor(NSColor.white.cgColor)
    context.move(to: CGPoint(x: 660, y: 752))
    context.addLine(to: CGPoint(x: 486, y: 866))
    context.addLine(to: CGPoint(x: 486, y: 638))
    context.closePath()
    context.fillPath()
    let bitmap = NSBitmapImageRep(cgImage: context.makeImage()!)
    try bitmap.representation(using: .png, properties: [:])!.write(to: icons.appendingPathComponent(name))
}
try FileManager.default.createDirectory(at: icons, withIntermediateDirectories: true)
var images: [[String: String]] = [["filename": "AppIcon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"]]
try render(1024, to: "AppIcon-1024.png")
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "AppIcon-mac-\(points)@\(scale)x.png"
        try render(points * scale, to: name)
        images.append(["filename": name, "idiom": "mac", "size": "\(points)x\(points)", "scale": "\(scale)x"])
    }
}
let info: [String: Any] = ["author": "xcode", "version": 1]
try JSONSerialization.data(withJSONObject: ["images": images, "info": info], options: [.prettyPrinted, .sortedKeys]).write(to: icons.appendingPathComponent("Contents.json"))
try JSONSerialization.data(withJSONObject: ["info": info], options: [.prettyPrinted, .sortedKeys]).write(to: assets.appendingPathComponent("Contents.json"))
