#!/usr/bin/env python3
"""Turn a tiny BMP of the wallpaper into pixel art: few colours, square pixels with a gap
between them, and stepped round corners. It is the picture that fastfetch shows.

    pixelart.py <image.bmp> <out.png> <size of a square> <gap> <number of colours>

Every pixel of the BMP becomes one square. The gaps are see-through, so the terminal's
background shows in them. sync.sh makes the BMP with sips.
"""
import os, struct, sys, zlib
from palette import kmeans, read_bmp

RADIUS = 4      # of the corners, in squares
VIVID = 1.15    # a bit more colour, as mixing it down to so few pixels makes it duller

def vivid(p):
    grey = sum(p) / 3
    return tuple(max(0.0, min(1.0, grey + (c - grey) * VIVID)) for c in p)

def outside(x, y, w, h):
    """Whether a square is cut off by a round corner"""
    dx, dy = RADIUS - 0.5 - min(x, w - 1 - x), RADIUS - 0.5 - min(y, h - 1 - y)
    return dx > 0 and dy > 0 and dx * dx + dy * dy > RADIUS * RADIUS

def main():
    image, out = sys.argv[1:3]
    size, gap, count = (int(a) for a in sys.argv[3:6])
    rows = [[vivid(p) for p in r] for r in read_bmp(image)]
    w, h = len(rows[0]), len(rows)
    colours = [c for c, _ in kmeans([p for r in rows for p in r], count)]
    clear, step = bytes(4), size + gap
    data = []
    for y, r in enumerate(rows):
        line = b'\0'
        for x, p in enumerate(r):
            c = min(colours, key=lambda c: sum((a - b) ** 2 for a, b in zip(c, p)))
            line += (clear if outside(x, y, w, h) else bytes([round(v * 255) for v in c] + [255])) * size + clear * gap
        data.append(line * size + (b'\0' + clear * (w * step)) * gap)
    def chunk(kind, body):
        return struct.pack('>I', len(body)) + kind + body + struct.pack('>I', zlib.crc32(kind + body))
    with open(out + '.new', 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w * step, h * step, 8, 6, 0, 0, 0))
                + chunk(b'IDAT', zlib.compress(b''.join(data), 9)) + chunk(b'IEND', b''))
    os.replace(f.name, out)

if __name__ == '__main__':
    main()
