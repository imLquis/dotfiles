// Draws a month for the clock's pop-up (see calendar_click.sh), at twice its size for
// Retina screens. Prints "<width> <height>" in points.
//   calendar_image.js <out.png> <font family> <YYYY-M-D> <bright> <normal> <dim> <dark>
ObjC.import("AppKit");

const CELL = 32, ROW = 30, PAD = 14, TITLE = 38, DAYS = 24, BOX = 26;

const color = (hex) => { // 0xAARRGGBB
  const v = (i) => parseInt(hex.substr(i, 2), 16) / 255;
  return $.NSColor.colorWithSRGBRedGreenBlueAlpha(v(4), v(6), v(8), v(2));
};

function run([out, family, date, bright, normal, dim, dark]) {
  const [year, month, today] = date.split("-").map(Number);
  const first = (new Date(year, month - 1, 1).getDay() + 6) % 7; // Monday = 0
  const count = new Date(year, month, 0).getDate();
  const weeks = Math.ceil((first + count) / 7);
  const width = 7 * CELL + 2 * PAD, height = TITLE + DAYS + weeks * ROW + PAD - 4;

  const rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
    null, width * 2, height * 2, 8, 4, true, false, $.NSCalibratedRGBColorSpace, 0, 0);
  rep.size = $.NSMakeSize(width, height);
  $.NSGraphicsContext.saveGraphicsState;
  $.NSGraphicsContext.setCurrentContext($.NSGraphicsContext.graphicsContextWithBitmapImageRep(rep));

  // text centred on x and on y (from the top); weight 5 = regular, 9 = bold
  const text = (s, x, y, size, weight, hex) => {
    let font = $.NSFontManager.sharedFontManager.fontWithFamilyTraitsWeightSize(family, 0, weight, size);
    if (!font || font.isNil()) font = $.NSFont.systemFontOfSizeWeight(size, weight > 6 ? 0.4 : 0);
    const attrs = $.NSMutableDictionary.alloc.init;
    attrs.setObjectForKey(font, $.NSFontAttributeName);
    attrs.setObjectForKey(color(hex), $.NSForegroundColorAttributeName);
    const str = $(s);
    // On the middle of the digits, not of the line, which includes room for descenders
    const baseline = height - y - font.capHeight / 2;
    str.drawAtPointWithAttributes($.NSMakePoint(x - str.sizeWithAttributes(attrs).width / 2, baseline + font.descender), attrs);
  };
  const column = (i) => PAD + CELL * (i + 0.5);

  const name = ["January", "February", "March", "April", "May", "June", "July", "August",
    "September", "October", "November", "December"][month - 1];
  text(`${name} ${year}`, width / 2, TITLE / 2 + 3, 14, 9, bright);
  ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"].forEach((d, i) =>
    text(d, column(i), TITLE + DAYS / 2, 11, 5, dim));

  for (let day = 1; day <= count; day++) {
    const i = first + day - 1, x = column(i % 7);
    const y = TITLE + DAYS + ROW * (Math.floor(i / 7) + 0.5);
    if (day === today) {
      color(bright).setFill;
      $.NSBezierPath.bezierPathWithRoundedRectXRadiusYRadius(
        $.NSMakeRect(x - BOX / 2, height - y - BOX / 2, BOX, BOX), 8, 8).fill;
    }
    text(String(day), x, y, 13, day === today ? 9 : 5, day === today ? dark : i % 7 > 4 ? dim : normal);
  }

  $.NSGraphicsContext.restoreGraphicsState;
  rep.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $.NSDictionary.dictionary)
    .writeToFileAtomically(out, true);
  return `${width} ${height}`;
}
