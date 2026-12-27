// grain: a film/paper grain over the whole screen.
//
// One borderless, click-through window per display, above everything and on
// every Space, filled with a small tiled noise texture. The texture is drawn
// once at launch and handed to the window server as a pattern colour: there are
// no timers and no redraws, so it costs no CPU while running (it is
// re-made only when displays change). It is hidden from screenshots and screen
// recordings.
//
// Usage: grain [--opacity 0.12] [--size 1] [--warm 0.35]
//   --opacity  strength of the grain, 0..1 (default 0.12)
//   --size     grain size in device pixels, 1 = finest (default 1)
//   --warm     how much the light specks lean beige instead of white, 0..1
// Build: grain/build.sh. Toggle: grain/grain.sh

import AppKit

struct Options {
    var opacity: CGFloat = 0.12
    var size: Int = 1
    var warm: CGFloat = 0.35
}

func parseOptions() -> Options {
    var o = Options()
    var args = CommandLine.arguments.dropFirst().makeIterator()
    while let a = args.next() {
        guard let v = args.next() else { break }
        switch a {
        case "--opacity": o.opacity = CGFloat(Double(v) ?? 0.12)
        case "--size": o.size = max(1, Int(v) ?? 1)
        case "--warm": o.warm = CGFloat(Double(v) ?? 0.35)
        default: break
        }
    }
    return o
}

/// A tile of monochrome noise: light and dark specks with small alpha, so it
/// reads as grain on dark and light colours alike.
func makeNoiseImage(scale: CGFloat, o: Options) -> NSImage {
    // tile size in device pixels: about 256, big enough that repeats don't show, and
    // a whole number of grains, so there is no gap at the tile edge
    let cells = max(1, 256 / o.size)
    let px = cells * o.size
    var rgba = [UInt8](repeating: 0, count: px * px * 4)
    var rng = SystemRandomNumberGenerator()
    // warm light speck: parchment-ish instead of pure white
    let lr = 1.0, lg = 1.0 - 0.06 * o.warm, lb = 1.0 - 0.18 * o.warm
    for cy in 0..<cells {
        for cx in 0..<cells {
            // sum of uniforms ~ gaussian, in -1...1
            var n = 0.0
            for _ in 0..<3 { n += Double.random(in: -1...1, using: &rng) }
            n /= 3
            let a = min(1.0, abs(n) * 2) * Double(o.opacity)
            let (r, g, b) = n > 0 ? (lr, lg, lb) : (0.0, 0.0, 0.0)
            // premultiplied alpha
            let pr = UInt8(r * a * 255), pg = UInt8(g * a * 255), pb = UInt8(b * a * 255)
            let pa = UInt8(a * 255)
            for dy in 0..<o.size {
                for dx in 0..<o.size {
                    let i = ((cy * o.size + dy) * px + (cx * o.size + dx)) * 4
                    rgba[i] = pr; rgba[i + 1] = pg; rgba[i + 2] = pb; rgba[i + 3] = pa
                }
            }
        }
    }
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: px * 4, bitsPerPixel: 32)!
    rgba.withUnsafeBytes { memcpy(rep.bitmapData!, $0.baseAddress!, px * px * 4) }
    // size in points, so one texture pixel = one device pixel on Retina
    rep.size = NSSize(width: CGFloat(px) / scale, height: CGFloat(px) / scale)
    let img = NSImage(size: rep.size)
    img.addRepresentation(rep)
    return img
}

final class Overlay: NSObject, NSApplicationDelegate {
    let o = parseOptions()
    var windows: [NSWindow] = []

    func applicationDidFinishLaunching(_ n: Notification) {
        build()
        NotificationCenter.default.addObserver(
            self, selector: #selector(build),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    @objc func build() {
        windows.forEach { $0.orderOut(nil) }
        windows = NSScreen.screens.map { screen in
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless,
                             backing: .buffered, defer: false)
            w.setFrame(screen.frame, display: false)
            w.isOpaque = false
            w.hasShadow = false
            w.ignoresMouseEvents = true
            w.level = .screenSaver
            w.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle,
                                    .fullScreenAuxiliary]
            w.sharingType = .none  // not in screenshots / recordings
            w.backgroundColor = NSColor(patternImage:
                makeNoiseImage(scale: screen.backingScaleFactor, o: o))
            w.orderFrontRegardless()
            return w
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)  // no Dock icon, no menu bar
let delegate = Overlay()
app.delegate = delegate
app.run()
