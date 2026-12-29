// Runs while an island pop-up is open (see popup.sh). Prints "close" on a click
// outside the bar and its pop-ups, or when another window comes to the front;
// prints "gone" once the pop-up was closed some other way. Needs no permissions.
ObjC.import("AppKit");
ObjC.import("CoreGraphics");

const POPUP_LAYER = 101;
// Mouse-downs so far, left + right: a counter, so that no quick tap is missed
const clicks = () => $.CGEventSourceCounterForEventType(0, 1) + $.CGEventSourceCounterForEventType(0, 3);
const windows = () => ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo(1, 0)));
const front = (list) => (list.find((w) => w.kCGWindowLayer === 0) || {}).kCGWindowNumber;
const bar = (list) => list.filter((w) => w.kCGWindowOwnerName === "sketchybar");

function onBar(list) {
  const p = $.CGEventGetLocation($.CGEventCreate($()));
  return bar(list).some(({ kCGWindowBounds: b }) =>
    p.x >= b.X && p.x < b.X + b.Width && p.y >= b.Y && p.y < b.Y + b.Height);
}

function run() {
  let seen = clicks();
  const first = front(windows());
  for (let i = 0; ; i++) {
    delay(0.05);
    const now = clicks();
    if (now === seen && i % 4) continue; // the window list only every 0.2 s
    const list = windows();
    if (now !== seen && !onBar(list)) return "close";
    seen = now;
    if (front(list) !== first) return "close";
    if (i >= 8 && !bar(list).some((w) => w.kCGWindowLayer === POPUP_LAYER && w.kCGWindowBounds.X > -9000)) return "gone";
  }
}
