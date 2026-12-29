// Draws pictures for the pop-ups where rows of text can't hold the layout, at twice
// their size for Retina screens. Prints "<width> <height>" in points.
//   draw.js month <out.png> <font family> <YYYY-M-D> <bright> <normal> <dim> <dark>
//   draw.js song <out.png> <font family> <title> <artist> <cover or ""> <bright> <normal> <dim> <tile>
ObjC.import("AppKit");

const color = (hex) => { // 0xAARRGGBB
  const v = (i) => parseInt(hex.substr(i, 2), 16) / 255;
  return $.NSColor.colorWithSRGBRedGreenBlueAlpha(v(4), v(6), v(8), v(2));
};

const box = (x, y, w, h, radius) =>
  $.NSBezierPath.bezierPathWithRoundedRectXRadiusYRadius($.NSMakeRect(x, y, w, h), radius, radius);

// canvas <out> <width> <height> <family> <draw(text)>: text(s, x, y, size, weight, hex, maxWidth)
// is centred on x, or starts there if it has a maxWidth, which cuts it off with "…".
// y is the middle of the letters, from the top. Weight 5 = regular, 9 = bold.
function canvas(out, width, height, family, draw) {
  const rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
    null, width * 2, height * 2, 8, 4, true, false, $.NSCalibratedRGBColorSpace, 0, 0);
  rep.size = $.NSMakeSize(width, height);
  $.NSGraphicsContext.saveGraphicsState;
  $.NSGraphicsContext.setCurrentContext($.NSGraphicsContext.graphicsContextWithBitmapImageRep(rep));
  draw((s, x, y, size, weight, hex, maxWidth) => {
    let font = $.NSFontManager.sharedFontManager.fontWithFamilyTraitsWeightSize(family, 0, weight, size);
    if (!font || font.isNil()) font = $.NSFont.systemFontOfSizeWeight(size, weight > 6 ? 0.4 : 0);
    const attrs = $.NSMutableDictionary.alloc.init;
    attrs.setObjectForKey(font, $.NSFontAttributeName);
    attrs.setObjectForKey(color(hex), $.NSForegroundColorAttributeName);
    const wide = (t) => $(t).sizeWithAttributes(attrs).width;
    if (maxWidth && wide(s) > maxWidth) {
      const chars = Array.from(s);
      while (chars.length && wide(chars.join("").trimEnd() + "…") > maxWidth) chars.pop();
      s = chars.join("").trimEnd() + "…";
    }
    const at = $.NSMakePoint(maxWidth ? x : x - wide(s) / 2, height - y - font.capHeight / 2 + font.descender);
    $(s).drawAtPointWithAttributes(at, attrs);
  });
  $.NSGraphicsContext.restoreGraphicsState;
  rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $.NSDictionary.dictionary)
    .writeToFileAtomically(out, true);
  return `${width} ${height}`;
}

function month(out, family, date, bright, normal, dim, dark) {
  const CELL = 32, ROW = 30, PAD = 14, TITLE = 38, DAYS = 24, BOX = 26;
  const [year, month, today] = date.split("-").map(Number);
  const first = (new Date(year, month - 1, 1).getDay() + 6) % 7; // Monday = 0
  const count = new Date(year, month, 0).getDate();
  const width = 7 * CELL + 2 * PAD;
  const height = TITLE + DAYS + Math.ceil((first + count) / 7) * ROW + PAD - 4;
  const column = (i) => PAD + CELL * (i + 0.5);
  const name = ["January", "February", "March", "April", "May", "June", "July", "August",
    "September", "October", "November", "December"][month - 1];

  return canvas(out, width, height, family, (text) => {
    text(`${name} ${year}`, width / 2, TITLE / 2 + 3, 14, 9, bright);
    ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].forEach((d, i) =>
      text(d, column(i), TITLE + DAYS / 2, 11, 5, dim));
    for (let day = 1; day <= count; day++) {
      const i = first + day - 1, x = column(i % 7);
      const y = TITLE + DAYS + ROW * (Math.floor(i / 7) + 0.5);
      if (day === today) {
        color(bright).setFill;
        box(x - BOX / 2, height - y - BOX / 2, BOX, BOX, 8).fill;
      }
      text(String(day), x, y, 13, day === today ? 9 : 5, day === today ? dark : i % 7 > 4 ? dim : normal);
    }
  });
}

function song(out, family, title, artist, cover, bright, normal, dim, tile) {
  const COVER = 56, PAD = 12, TEXT = 170;
  const width = PAD + COVER + PAD + TEXT, height = COVER + 2 * PAD;
  return canvas(out, width, height, family, (text) => {
    const image = cover ? $.NSImage.alloc.initWithContentsOfFile(cover) : null;
    const frame = box(PAD, PAD, COVER, COVER, 8);
    if (image && !image.isNil()) {
      $.NSGraphicsContext.saveGraphicsState;
      frame.addClip;
      // Fill the square, cutting off what sticks out of a cover that isn't one
      const { width: w, height: h } = image.size, scale = Math.max(COVER / w, COVER / h);
      image.drawInRect($.NSMakeRect(PAD + (COVER - w * scale) / 2, PAD + (COVER - h * scale) / 2, w * scale, h * scale));
      $.NSGraphicsContext.restoreGraphicsState;
    } else {
      color(tile).setFill;
      frame.fill;
      text("♪", PAD + COVER / 2, height / 2, 22, 5, dim);
    }
    const x = PAD + COVER + PAD;
    text(title, x, height / 2 - (artist ? 10 : 0), 13, 9, bright, TEXT);
    if (artist) text(artist, x, height / 2 + 11, 12, 5, normal, TEXT);
  });
}

function run([what, ...args]) {
  return { month, song }[what](...args);
}
