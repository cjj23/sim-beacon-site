#!/usr/bin/env swift
// Renders a composition (optional bg, optional image, text blocks) to a PNG.
// Usage: swift rendertext.swift spec.json out.png
import AppKit
import Foundation

func fail(_ m: String) -> Never { FileHandle.standardError.write(Data((m+"\n").utf8)); exit(1) }

let args = CommandLine.arguments
guard args.count >= 3 else { fail("usage: rendertext.swift spec.json out.png") }
guard let specData = try? Data(contentsOf: URL(fileURLWithPath: args[1])),
      let spec = try? JSONSerialization.jsonObject(with: specData) as? [String: Any] else { fail("bad spec") }
let outPath = args[2]

func color(_ hex: String?, _ alpha: Double = 1) -> NSColor {
    guard var h = hex else { return .clear }
    if h.hasPrefix("#") { h.removeFirst() }
    var v: UInt64 = 0; Scanner(string: h).scanHexInt64(&v)
    let r = CGFloat((v >> 16) & 0xff)/255, g = CGFloat((v >> 8) & 0xff)/255, b = CGFloat(v & 0xff)/255
    return NSColor(red: r, green: g, blue: b, alpha: CGFloat(alpha))
}

let w = (spec["w"] as? Int) ?? 1920
let h = (spec["h"] as? Int) ?? 1080

guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { fail("rep") }
rep.size = NSSize(width: w, height: h)   // 1 px == 1 unit (no retina scaling)
guard let gctx = NSGraphicsContext(bitmapImageRep: rep) else { fail("ctx") }
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = gctx
let ctx = gctx.cgContext
// Note: AppKit origin is bottom-left; we convert cy (from top) below.

// Background
if let bg = spec["bg"] as? String {
    color(bg).setFill(); NSRect(x: 0, y: 0, width: w, height: h).fill()
}

// Image (e.g. app icon), with optional corner radius. Coords from top-left.
if let im = spec["image"] as? [String: Any], let p = im["path"] as? String,
   let pic = NSImage(contentsOfFile: p) {
    let ix = CGFloat((im["x"] as? Double) ?? 0)
    let iw = CGFloat((im["w"] as? Double) ?? Double(pic.size.width))
    let ih = CGFloat((im["h"] as? Double) ?? Double(pic.size.height))
    let iyTop = CGFloat((im["y"] as? Double) ?? 0)
    let iy = CGFloat(h) - iyTop - ih           // flip to bottom-left origin
    let rect = NSRect(x: ix, y: iy, width: iw, height: ih)
    if let rad = im["radius"] as? Double {
        let path = NSBezierPath(roundedRect: rect, xRadius: CGFloat(rad), yRadius: CGFloat(rad))
        ctx.saveGState(); path.addClip()
        pic.draw(in: rect); ctx.restoreGState()
    } else { pic.draw(in: rect) }
}

// Text blocks
let texts = (spec["texts"] as? [[String: Any]]) ?? []
for t in texts {
    let text = (t["text"] as? String) ?? ""
    let size = CGFloat((t["size"] as? Double) ?? 44)
    let weightName = (t["weight"] as? String) ?? "semibold"
    let weight: NSFont.Weight = ["regular": .regular, "medium": .medium, "semibold": .semibold,
                                 "bold": .bold, "heavy": .heavy, "black": .black][weightName] ?? .semibold
    let font = NSFont.systemFont(ofSize: size, weight: weight)
    let fg = color(t["color"] as? String ?? "#FFFFFF", (t["alpha"] as? Double) ?? 1)
    let para = NSMutableParagraphStyle()
    let alignName = (t["align"] as? String) ?? "center"
    para.alignment = ["center": .center, "left": .left, "right": .right][alignName] ?? .center
    para.lineSpacing = CGFloat((t["lineSpacing"] as? Double) ?? 4)
    var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: fg, .paragraphStyle: para]
    if let tr = t["tracking"] as? Double { attrs[.kern] = CGFloat(tr) }
    let astr = NSAttributedString(string: text, attributes: attrs)
    let bounds = astr.boundingRect(with: NSSize(width: Double(w), height: .greatestFiniteMagnitude),
                                   options: [.usesLineFragmentOrigin, .usesFontLeading])
    let tw = ceil(bounds.width), th = ceil(bounds.height)
    let cxRaw = (t["cx"] as? Double) ?? -1
    let cx = cxRaw < 0 ? CGFloat(w)/2 : CGFloat(cxRaw)
    let cyTop = CGFloat((t["cy"] as? Double) ?? Double(h)/2)
    let pad = CGFloat((t["pad"] as? Double) ?? 22)
    // box
    let boxW = tw + pad*2, boxH = th + pad*2
    let boxXtl = cx - boxW/2
    let boxYtl = cyTop - boxH/2
    let boxY = CGFloat(h) - boxYtl - boxH
    if (t["box"] as? Bool) ?? false {
        let bcol = color(t["boxColor"] as? String ?? "#0B1B2A", (t["boxAlpha"] as? Double) ?? 0.7)
        let rad = CGFloat((t["radius"] as? Double) ?? 14)
        let rect = NSRect(x: boxXtl, y: boxY, width: boxW, height: boxH)
        bcol.setFill()
        NSBezierPath(roundedRect: rect, xRadius: rad, yRadius: rad).fill()
    }
    // draw text centered within a rect of text size at the center point
    let txtXtl = cx - tw/2
    let txtYtl = cyTop - th/2
    let txtY = CGFloat(h) - txtYtl - th
    astr.draw(with: NSRect(x: txtXtl, y: txtY, width: tw, height: th),
              options: [.usesLineFragmentOrigin, .usesFontLeading])
}

NSGraphicsContext.restoreGraphicsState()
guard let png = rep.representation(using: .png, properties: [:]) else { fail("png encode failed") }
try? png.write(to: URL(fileURLWithPath: outPath))
FileHandle.standardError.write(Data("wrote \(outPath)\n".utf8))
