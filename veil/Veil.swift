// veil: fake window transparency.
//
// One borderless, click-through window per display, above normal windows, showing
// the wallpaper at low opacity. Windows look slightly see-through; over the bare
// desktop it blends the wallpaper with itself, so nothing changes there. It sits
// below menus and the grain overlay.
//
// Wallpaper changes are watched to reaply quickly when wallpaper changes
// This is needed to prevent double-exposure wallpapers
//
// Usage: veil [--opacity 0.06] [--blur 8]
//   --opacity  how see-through windows look, 0..1 (default 0.06)
//   --blur     blur radius in points, 0 = sharp (default 8)
// Build: veil/build.sh. Toggle: veil/veil.sh

import AppKit
import CoreImage

func option(_ name: String) -> String? {
    let a = CommandLine.arguments
    guard let i = a.firstIndex(of: name), i + 1 < a.count else { return nil }
    return a[i + 1]
}

/// The wallpaper scaled to fill the screen and centred, as macOS draws it in
/// "Fill Screen" mode. Blurred, a quarter of the display's resolution is enough
/// (the window server scales it up smoothly) and takes far less memory.
func renderWallpaper(_ url: URL, for screen: NSScreen, blur: CGFloat) -> CGImage? {
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(
            src, 0, [kCGImageSourceShouldCache: false] as CFDictionary)
    else { return nil }
    let scale = screen.backingScaleFactor / (blur >= 4 ? 4 : 1)
    let W = (screen.frame.width * scale).rounded()
    let H = (screen.frame.height * scale).rounded()
    guard let ctx = CGContext(
        data: nil, width: Int(W), height: Int(H), bitsPerComponent: 8, bytesPerRow: 0,
        space: screen.colorSpace?.cgColorSpace ?? CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
            | CGBitmapInfo.byteOrder32Little.rawValue)
    else { return nil }
    let s = max(W / CGFloat(img.width), H / CGFloat(img.height))
    let w = CGFloat(img.width) * s, h = CGFloat(img.height) * s
    ctx.interpolationQuality = .high
    ctx.draw(img, in: CGRect(x: (W - w) / 2, y: (H - h) / 2, width: w, height: h))
    guard let sharp = ctx.makeImage(), blur > 0 else { return ctx.makeImage() }
    let ci = CIImage(cgImage: sharp)
    let soft = ci.clampedToExtent().applyingGaussianBlur(sigma: blur * scale)
    return CIContext(options: [.cacheIntermediates: false])
        .createCGImage(soft, from: ci.extent, format: .BGRA8, colorSpace: sharp.colorSpace)
}

final class Veil: NSObject, NSApplicationDelegate {
    let opacity = min(max(option("--opacity").flatMap(Float.init) ?? 0.06, 0), 1)
    let blur = max(option("--blur").flatMap(Double.init) ?? 8, 0)
    var windows: [NSWindow] = []
    var shown: [URL?] = []
    var watcher: DispatchSourceFileSystemObject?

    func applicationDidFinishLaunching(_ n: Notification) {
        rebuild()
        NotificationCenter.default.addObserver(
            self, selector: #selector(rebuild),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        for name in [NSWorkspace.activeSpaceDidChangeNotification,
                     NSWorkspace.didActivateApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(
                self, selector: #selector(refresh), name: name, object: nil)
        }
        watchWallpaper()
    }

    func watchWallpaper() {
            let store = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent("Library/Application Support/com.apple.wallpaper/store")
            let fd = open(store.path, O_EVTONLY)
            guard fd >= 0 else { return }
            let source = DispatchSource.makeFileSystemObjectSource(
                fileDescriptor: fd, eventMask: [.write, .rename], queue: .main
            )
            source.setEventHandler { [weak self] in self?.refresh() }
            source.setCancelHandler { close(fd) }
            source.resume()
            watcher = source
        }

    func wallpapers() -> [URL?] {
        NSScreen.screens.map { NSWorkspace.shared.desktopImageURL(for: $0) }
    }

    @objc func refresh() { if wallpapers() != shown { rebuild() } }

    @objc func rebuild() {
        windows.forEach { $0.orderOut(nil) }
        CATransaction.flush()
        shown = wallpapers()
        windows = zip(NSScreen.screens, shown).compactMap { screen, url in
            guard let url, let img = renderWallpaper(url, for: screen, blur: blur) else { return nil }
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless,
                             backing: .buffered, defer: false)
            w.isReleasedWhenClosed = false
            w.setFrame(screen.frame, display: false)
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false
            w.ignoresMouseEvents = true
            w.level = .floating  // above windows, below menus and the grain
            w.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            let v = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
            let layer = CALayer()
            layer.contents = img
            layer.contentsGravity = .resize
            layer.opacity = opacity
            layer.frame = v.bounds
            v.wantsLayer = true
            v.layer?.addSublayer(layer)
            w.contentView = v
            w.orderFrontRegardless()
            return w
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)  // no Dock icon, no menu bar
let delegate = Veil()
app.delegate = delegate
app.run()
