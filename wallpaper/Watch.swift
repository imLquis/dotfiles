// wallpaper-watch: runs sync.sh at start, when the wallpaper changes and when macOS switches
// between light and dark. It is told about changes instead of asking, so it uses no CPU.
//
// Usage: wallpaper-watch            watch (wallpaper.sh starts it at login)
//        wallpaper-watch picture    print the path of the main screen's desktop picture
// Build: wallpaper/build.sh

import AppKit

if CommandLine.arguments.dropFirst().first == "picture" {
    _ = NSApplication.shared // screens are only known to an app
    guard let screen = NSScreen.screens.first, let url = NSWorkspace.shared.desktopImageURL(for: screen) else { exit(1) }
    print(url.path)
    exit(0)
}

let script = Bundle.main.executableURL!.resolvingSymlinksInPath()
    .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("sync.sh")
var running = false, again = false
var pending: DispatchWorkItem?

/// One at a time; a change in the meantime runs it once more
func sync() {
    guard !running else { again = true; return }
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/bin/bash")
    process.arguments = [script.path]
    process.terminationHandler = { _ in
        DispatchQueue.main.async {
            running = false
            if again { again = false; sync() }
        }
    }
    do { try process.run(); running = true } catch { NSLog("sync.sh: \(error.localizedDescription)") }
}

/// Several changes come at once: wait for the last one
func changed() {
    pending?.cancel()
    let work = DispatchWorkItem(block: sync)
    pending = work
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
}

// macOS writes into the first folder when the wallpaper changes, WallpaperMachine into the
// second. Folders, because the files in them are replaced and not written to.
let support = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
let sources = ["com.apple.wallpaper/Store", "WallpaperMachine"].compactMap { folder -> DispatchSourceFileSystemObject? in
    let fd = open(support.appendingPathComponent(folder).path, O_EVTONLY)
    guard fd >= 0 else { return nil }
    let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fd, eventMask: [.write, .rename], queue: .main)
    source.setEventHandler(handler: changed)
    source.resume()
    return source
}
DistributedNotificationCenter.default().addObserver(
    forName: Notification.Name("AppleInterfaceThemeChangedNotification"), object: nil, queue: .main) { _ in changed() }

sync()
withExtendedLifetime(sources) { RunLoop.main.run() }
