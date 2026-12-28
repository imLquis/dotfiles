// Calendar helper for the bar. calendar.sh builds it into
// ~/.cache/sketchybar/SketchybarCalendar.app (outside the repo) and starts it.
//
// It stays in the background, without a Dock icon, and writes the event going
// on now and the next one to ~/.cache/sketchybar/calendar, one per line:
//   now|next <TAB> start <TAB> end <TAB> colour <TAB> link <TAB> title
// (start/end in epoch seconds, colour as 0xffRRGGBB; colour and link are "-" when
// missing, since the shell's `read` would merge empty tab fields).
// All of today's events, all-day ones first, go to calendar_today in the same
// format, with allday|timed as the first field. After a change to either file it
// sends `sketchybar --trigger calendar_update`. It refreshes every minute and
// whenever a calendar changes. Cancelled and declined events are
// skipped; all-day ones appear only in calendar_today.
// Without Calendar access the file holds the single word "denied".
//
// It is an app rather than a script because macOS asks for Calendar access on
// behalf of an app that says why it wants it, which sketchybar itself does not.

import AppKit
import EventKit

let store = EKEventStore()
let lookahead: TimeInterval = 12 * 3600
let cacheDir = NSHomeDirectory() + "/.cache/sketchybar"
let outFile = cacheDir + "/calendar"
let todayFile = cacheDir + "/calendar_today"
let sketchybar = ["/opt/homebrew/bin/sketchybar", "/usr/local/bin/sketchybar"]
  .first { FileManager.default.isExecutableFile(atPath: $0) }

var lastOutput: [String]?

func publish(_ text: String, today: String = "") {
  guard [text, today] != lastOutput else { return }  // nothing new: leave the bar alone
  lastOutput = [text, today]
  try? FileManager.default.createDirectory(atPath: cacheDir, withIntermediateDirectories: true)
  try? text.write(toFile: outFile, atomically: true, encoding: .utf8)
  try? today.write(toFile: todayFile, atomically: true, encoding: .utf8)
  guard let sketchybar else { return }
  let p = Process()
  p.executableURL = URL(fileURLWithPath: sketchybar)
  p.arguments = ["--trigger", "calendar_update"]
  try? p.run()
}

func hex(_ color: CGColor?) -> String {
  guard let c = color.flatMap({ NSColor(cgColor: $0)?.usingColorSpace(.sRGB) }) else { return "" }
  let v = [c.redComponent, c.greenComponent, c.blueComponent].map { Int(($0 * 255).rounded()) }
  return String(format: "0xff%02x%02x%02x", v[0], v[1], v[2])
}

// A video-call link: the event's URL field, or the first meeting link in
// its location or notes.
let meetingPattern = try! NSRegularExpression(
  pattern: #"https://[^\s<>"]*(zoom\.us/|meet\.google\.com/|teams\.microsoft\.com/|teams\.live\.com/|webex\.com/|facetime\.apple\.com/|whereby\.com/|meet\.jit\.si/)[^\s<>"]*"#)

func link(_ e: EKEvent) -> String {
  if let url = e.url?.absoluteString, url.hasPrefix("http") { return url }
  for text in [e.location, e.notes].compactMap({ $0 }) {
    let range = NSRange(text.startIndex..., in: text)
    if let m = meetingPattern.firstMatch(in: text, range: range), let r = Range(m.range, in: text) {
      return String(text[r])
    }
  }
  return ""
}

func clean(_ s: String?) -> String {
  (s ?? "").replacingOccurrences(of: "[\t\n\r]+", with: " ", options: .regularExpression)
    .trimmingCharacters(in: .whitespaces)
}

func line(_ kind: String, _ e: EKEvent) -> String {
  let title = clean(e.title).isEmpty ? "Untitled" : clean(e.title)
  return [kind, String(Int(e.startDate.timeIntervalSince1970)), String(Int(e.endDate.timeIntervalSince1970)),
          hex(e.calendar.cgColor), link(e), title].map { $0.isEmpty ? "-" : $0 }.joined(separator: "\t")
}

// Events that touch the given time span, without cancelled and declined ones
func events(from start: Date, to end: Date) -> [EKEvent] {
  store.events(matching: store.predicateForEvents(withStart: start, end: end, calendars: nil))
    .filter { e in
      e.status != .canceled && e.endDate > start && e.startDate < end
        && e.attendees?.first(where: { $0.isCurrentUser })?.participantStatus != .declined
    }
}

func todayLines() -> String {
  guard let day = Calendar.current.dateInterval(of: .day, for: Date()) else { return "" }
  let all = events(from: day.start, to: day.end).sorted { $0.startDate < $1.startDate }
  return (all.filter { $0.isAllDay }.map { line("allday", $0) }
    + all.filter { !$0.isAllDay }.map { line("timed", $0) }).joined(separator: "\n")
}

func refresh() {
  let now = Date()
  let events = events(from: now, to: now.addingTimeInterval(lookahead)).filter { !$0.isAllDay }
  // Several at once: the one that started last is the one you are in now.
  let current = events.filter { $0.startDate <= now }.max { $0.startDate < $1.startDate }
  let next = events.filter { $0.startDate > now }.min { $0.startDate < $1.startDate }
  var lines: [String] = []
  if let current { lines.append(line("now", current)) }
  if let next { lines.append(line("next", next)) }
  publish(lines.joined(separator: "\n"), today: todayLines())
}

func start() {
  NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { _ in
    refresh()
  }
  NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { _ in refresh() }
  refresh()
  // Every minute, on the minute, so "in 5 min" and "now" switch on time.
  let first = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 / 60).rounded(.down) * 60 + 60.5)
  let timer = Timer(fire: first, interval: 60, repeats: true) { _ in refresh() }
  RunLoop.main.add(timer, forMode: .common)
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
store.requestFullAccessToEvents { granted, _ in
  DispatchQueue.main.async {
    // Denied: quit, so the next start (calendar.sh checks every 2 min) sees a later grant.
    if granted { start() } else { publish("denied"); exit(0) }
  }
}
app.run()
