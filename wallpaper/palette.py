"""Colours from a picture of the wallpaper. themes.py turns them into files for each app.

How the colours are chosen
  * Tint: the wallpaper's hue, weighted by how colourful each pixel is, so even a
    faintly blue or warm picture gives faintly blue or warm greys. How strong the
    tint is follows how colourful the wallpaper is, and it always stays dim.
  * Accent: the most colourful area of the wallpaper (or the tint, if none stands out).
  * Readability: a bar can lie on any edge of the screen, so the strip of wallpaper that
    is hardest to read on is measured. Text gets just enough lightness to keep contrast
    there, with a chip on top as the worst case: primary text 6:1, secondary 4.5:1.
  * Dark mode: grey like OneDark, the greys lightly tinted with the wallpaper's hue (also a
    faint tint, if it is the same all over), with muted, dimmed colours.
  * Light mode: paper rather than white, darker, with ink on it, in a muted tone of the
    wallpaper: warm paper for red, brown and tan wallpapers, greyed sage for green, grey-blue
    for teal and blue, a soft warm grey for a grey one.
  * Appearance: in light mode the bar is light with dark text. Rex, Neovim, Zed, Zen, Obsidian
    and Vesktop get both appearances and switch with macOS; btop gets the current one.
Pure standard library, so no pip installs: sync.sh makes the BMP with sips.
"""
import colorsys, math, struct

# -- reading ------------------------------------------------------------------

def read_bmp(path):
    with open(path, 'rb') as f:
        data = f.read()
    if data[:2] != b'BM':
        raise SystemExit('not a BMP: ' + path)
    off = struct.unpack_from('<I', data, 10)[0]
    w, h = struct.unpack_from('<ii', data, 18)
    bpp = struct.unpack_from('<H', data, 28)[0]
    if bpp not in (24, 32):
        raise SystemExit('unsupported BMP depth: %d' % bpp)
    step = bpp // 8
    row = (w * step + 3) & ~3
    rows = []
    for y in range(abs(h)):
        base = off + y * row
        r = []
        for x in range(w):
            b, g, rr = data[base + x * step: base + x * step + 3]
            r.append((rr / 255.0, g / 255.0, b / 255.0))
        rows.append(r)
    if h > 0:                      # bottom-up BMP: make row 0 the top of the picture
        rows.reverse()
    return rows

def edge_strip(rows, edge):
    """Pixels of the wallpaper along one edge (about the outer 8%)."""
    h, w = len(rows), len(rows[0])
    n = max(2, round(h * 0.08)), max(2, round(w * 0.08))
    if edge == 'bottom':
        return [p for r in rows[-n[0]:] for p in r]
    if edge == 'left':
        return [p for r in rows for p in r[:n[1]]]
    if edge == 'right':
        return [p for r in rows for p in r[-n[1]:]]
    return [p for r in rows[:n[0]] for p in r]

# -- colour helpers -----------------------------------------------------------

def lin(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def luminance(rgb):
    r, g, b = (lin(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b

def contrast(a, b):
    la, lb = luminance(a), luminance(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)

def over(top, alpha, bottom):
    """top composited at alpha over bottom (sRGB, as the window server blends)."""
    return tuple(alpha * t + (1 - alpha) * b for t, b in zip(top, bottom))

def hls_rgb(h, l, s):
    return colorsys.hls_to_rgb(h % 1.0, max(0.0, min(1.0, l)), max(0.0, min(1.0, s)))

def hexc(rgb):
    return '%02x%02x%02x' % tuple(round(max(0.0, min(1.0, c)) * 255) for c in rgb)

def chroma(p):
    return max(p) - min(p)

# -- analysis -----------------------------------------------------------------

def tint_hue(px):
    """Chroma-weighted circular mean hue and the picture's mean colourfulness."""
    x = y = wsum = 0.0
    for p in px:
        h, l, s = colorsys.rgb_to_hls(*p)
        if not 0.06 < l < 0.94:
            continue
        w = chroma(p)
        x += w * math.cos(2 * math.pi * h)
        y += w * math.sin(2 * math.pi * h)
        wsum += w
    # how strong the colourful parts are: mean chroma of the most colourful fifth,
    # so a dark picture with vivid areas still counts as colourful
    chromas = sorted((chroma(p) for p in px), reverse=True)
    top = chromas[:max(1, len(chromas) // 5)]
    colourful = sum(top) / len(top)
    if wsum < 1e-6:
        return 0.0, 0.0, colourful
    coherence = math.hypot(x, y) / wsum     # 1 = one hue, 0 = hues cancel out
    return (math.atan2(y, x) / (2 * math.pi)) % 1.0, coherence, colourful

def kmeans(px, k=8, rounds=10):
    srt = sorted(px, key=luminance)
    cent = [srt[int((i + 0.5) * len(srt) / k)] for i in range(k)]
    groups = []
    for _ in range(rounds):
        groups = [[] for _ in cent]
        for p in px:
            i = min(range(len(cent)), key=lambda j: sum((p[t] - cent[j][t]) ** 2 for t in range(3)))
            groups[i].append(p)
        cent = [tuple(sum(c[t] for c in g) / len(g) for t in range(3)) if g else cent[i]
                for i, g in enumerate(groups)]
    return [(c, len(g) / len(px)) for c, g in zip(cent, groups) if g]

def accent_hue(px, fallback):
    best, score = None, 0.0
    for c, share in kmeans(px):
        h, l, s = colorsys.rgb_to_hls(*c)
        if share < 0.01 or not 0.12 < l < 0.92 or chroma(c) < 0.08:
            continue
        sc = chroma(c) * share ** 0.35
        if sc > score:
            best, score = h, sc
    return best if best is not None else fallback

# Yellow-green and green tints look like mould once they are dark and grey (dark yellow is olive),
# so the tint and the accent move out of them: to brown, which sits well next to green, and a
# little greyer. Hues in degrees: from BROWN_FROM they lean toward BROWN, fully from BROWN_FULL
# up to GREEN_TO; teal above that leans to the blue side instead, so nothing stays green.
BROWN, BROWN_FROM, BROWN_FULL, GREEN_TO, CYAN = 32, 38, 50, 160, 185
BROWN_GREYER = 0.25                             # saturation taken off a fully moved colour

def earthy(h):
    """A hue out of the greens, and how much of its saturation to keep."""
    d = (h % 1.0) * 360
    if BROWN_FROM < d < BROWN_FULL:
        w = (d - BROWN_FROM) / (BROWN_FULL - BROWN_FROM)
        return (d + w * (BROWN - d)) / 360, 1 - BROWN_GREYER * w
    if BROWN_FULL <= d <= GREEN_TO:
        return BROWN / 360, 1 - BROWN_GREYER
    if GREEN_TO < d < 200:                      # teal .. cyan: squeeze onto CYAN .. 200
        return (CYAN + (d - GREEN_TO) * (200 - CYAN) / (200 - GREEN_TO)) / 360, 1.0
    return h, 1.0

def bright_backdrop(strip):
    """The colour of the brighter part of the strip (80th percentile by luminance).
    The bar's blur evens out single bright pixels, so the very brightest are ignored."""
    srt = sorted(strip, key=luminance)
    top = srt[int(len(srt) * 0.7):] or srt
    return tuple(sum(p[t] for p in top) / len(top) for t in range(3))

def dark_backdrop(strip):
    """Light mode's worst case: the darker part of the strip (30th percentile and below)."""
    srt = sorted(strip, key=luminance)
    low = srt[:max(1, int(len(srt) * 0.3))]
    return tuple(sum(p[t] for p in low) / len(low) for t in range(3))

def lightness_needed(h, s, l_start, l_limit, target, backdrops):
    """From l_start, step toward l_limit (lighter in dark mode, darker in light mode)
    until the colour reaches the contrast target on every backdrop: as dim as allowed."""
    step = 0.01 if l_limit >= l_start else -0.01
    l = l_start
    while (l - l_limit) * step <= 1e-9:
        if all(contrast(hls_rgb(h, l, s), b) >= target for b in backdrops):
            return l, True
        l += step
    return l_limit, False

# -- palette ------------------------------------------------------------------

# Per appearance: glass lightness, chip (tone, opacity on dark / light wallpaper),
# and for each text colour: (start lightness, limit, contrast target).
MODES = {
    'dark': dict(glass_l=lambda ts: 0.14 + 0.02 * ts, chip_l=0.80, chip_alpha=(0.19, 0.12),
                 GREY_4=(0.80, 0.94, 6.0), GREY_3=(0.58, 0.85, 4.5), GREY_2=(0.34, 0.65, 2.2),
                 WHITE=(0.90, 0.97, 7.0), ACCENT=(0.64, 0.86, 4.5), NAMED=(0.64, 0.84, 4.5)),
    'light': dict(glass_l=lambda ts: 0.86 - 0.03 * ts, chip_l=0.30, chip_alpha=(0.10, 0.08),
                  GREY_4=(0.24, 0.05, 6.0), GREY_3=(0.42, 0.15, 4.5), GREY_2=(0.64, 0.35, 2.2),
                  WHITE=(0.14, 0.03, 7.0), ACCENT=(0.40, 0.18, 4.5), NAMED=(0.40, 0.18, 4.5)),
}

# -- catppuccin's slots --------------------------------------------------------

# Catppuccin's named colours as (hue, saturation factor, lightness offset). Lavender
# is the wallpaper's accent (it is the vault's accent, heading, bold and italic colour).
CTP_NAMED = dict(rosewater=(0.03, 0.55, 0.10), flamingo=(0.00, 0.65, 0.06), pink=(0.90, 0.85, 0.02),
                 mauve=(0.76, 0.85, 0.00), red=(0.98, 1.00, 0.00), maroon=(0.99, 0.80, -0.02),
                 peach=(0.06, 1.00, 0.02), yellow=(0.12, 1.00, 0.04), green=(0.27, 0.85, 0.00),
                 teal=(0.46, 0.85, 0.00), sky=(0.53, 0.85, 0.04), sapphire=(0.55, 0.90, -0.02),
                 blue=(0.61, 0.90, 0.00))

# Per appearance, for the named colours and the accent: (start lightness, limit), and
# whether they get lighter (dark mode) or darker to reach contrast on the base.
CTP_MODES = {
    'dark': dict(named_l=(0.62, 0.88), accent_l=(0.68, 0.90), lighter=True),    # dimmer than catppuccin's
    'light': dict(named_l=(0.44, 0.20), accent_l=(0.42, 0.18), lighter=False),
}

def inks(M, base, ts, ah, as_, nudge, soften=1.0):
    """The named colours and the accent (lavender), each just far enough from base to read.
    soften < 1 makes them greyer."""
    pal = {}
    ns = (0.45 + 0.20 * ts) * soften           # named colours: soft, a bit richer on colourful walls
    for k, (h, sf, dl) in CTP_NAMED.items():
        hh = nudge(h)
        l0, lim = M['named_l']
        l, _ = lightness_needed(hh, ns * sf, l0 + (dl if M['lighter'] else -dl), lim, 4.5, [base])
        pal[k] = hls_rgb(hh, l, ns * sf)
    acc_s = (as_ + 0.35 * min(1.0, ts * 2)) * soften   # as colourful as the wallpaper: grey wall, grey accent
    l0, lim = M['accent_l']
    l, _ = lightness_needed(ah, acc_s, l0, lim, 6.0, [base])
    pal['lavender'] = hls_rgb(ah, l, acc_s)
    return pal

# -- dark: grey, after OneDark --------------------------------------------------

# Dark mode is grey like OneDark: its lightnesses (background about 0.17, not black), the
# greys only lightly tinted with the wallpaper's hue, and muted, dimmed colours on them.
# Each grey is (lightness, share of the tint's saturation).
GREY = dict(crust=(0.105, 1.0), mantle=(0.135, 1.0), base=(0.165, 1.0), surface0=(0.205, 0.95),
            surface1=(0.245, 0.9), surface2=(0.285, 0.85), overlay0=(0.40, 0.7), overlay1=(0.47, 0.65),
            overlay2=(0.54, 0.6), subtext0=(0.63, 0.55), subtext1=(0.70, 0.5), text=(0.79, 0.45))
GREY_INK = 0.70                                # saturation kept in the named colours and the accent

def grey_saturation(strength):
    """The greys' saturation: 0.02 on a grey wallpaper, up to 0.13 (OneDark's own) on a
    clearly tinted one."""
    return 0.02 + 0.11 * strength

def grey_palette(th, gs, ts, ah, as_, nudge):
    pal = {name: hls_rgb(th, l, gs * w) for name, (l, w) in GREY.items()}
    return dict(pal, **inks(CTP_MODES['dark'], pal['base'], ts, ah, as_, nudge, GREY_INK))

# -- light: paper ---------------------------------------------------------------

# Light mode is paper rather than white: darker (0.84), with dark ink, in a muted tone of the
# wallpaper. Each grey is (lightness, saturation), the saturation scaled by the tone's factor.
PAPER = dict(crust=(0.77, 0.40), mantle=(0.805, 0.42), base=(0.84, 0.45), surface0=(0.78, 0.40),
             surface1=(0.74, 0.37), surface2=(0.70, 0.34), overlay0=(0.55, 0.22), overlay1=(0.48, 0.22),
             overlay2=(0.41, 0.22), subtext0=(0.34, 0.24), subtext1=(0.26, 0.28), text=(0.17, 0.35))
PAPER_INK = 0.85                               # saturation kept in the named colours and the accent

# The paper's tone: warm wallpapers (red, brown, tan, yellow) keep their hue and a paper's
# warmth, green turns into a greyed khaki-sage, teal and blue into grey-blue slate, purple into a
# mauve grey. Anchors in degrees of the wallpaper's tint hue: (hue, the paper's hue, how much
# of the paper's saturation it keeps). Between them linear; 150 .. 170 is past mint quickly.
PAPER_TONES = [(0, 8, 0.80), (20, 20, 0.95), (40, 38, 1.00), (60, 50, 0.85), (90, 60, 0.55),
               (150, 92, 0.45), (170, 188, 0.42), (200, 205, 0.42), (230, 220, 0.42),
               (270, 262, 0.48), (320, 330, 0.60), (360, 368, 0.80)]
PAPER_HUE = 38 / 360                           # plain parchment, softly, for a grey wallpaper
PAPER_PLAIN = 0.30                             # its saturation factor there

def paper_tone(th, strength):
    """The paper's hue and saturation factor: the muted tone of PAPER_TONES for a tinted
    wallpaper, a soft warm grey for a grey one. Mixed as colours (hue as the angle, the factor
    as the length), not along the hue circle, so a faint blue never passes through green."""
    d = (th % 1.0) * 360
    for (d0, h0, k0), (d1, h1, k1) in zip(PAPER_TONES, PAPER_TONES[1:]):
        if d0 <= d <= d1:
            t = (d - d0) / (d1 - d0)
            h, k = (h0 + t * (h1 - h0)) / 360, k0 + t * (k1 - k0)
            break
    w = min(1.0, strength * 2.5)               # how far the paper follows the wallpaper
    x = (1 - w) * PAPER_PLAIN * math.cos(2 * math.pi * PAPER_HUE) + w * k * math.cos(2 * math.pi * h)
    y = (1 - w) * PAPER_PLAIN * math.sin(2 * math.pi * PAPER_HUE) + w * k * math.sin(2 * math.pi * h)
    return (math.atan2(y, x) / (2 * math.pi)) % 1.0, math.hypot(x, y)

def paper_palette(h, k, ts, ah, as_, nudge):
    pal = {name: hls_rgb(h, l, s * k) for name, (l, s) in PAPER.items()}
    return dict(pal, **inks(CTP_MODES['light'], pal['base'], ts, ah, as_, nudge, PAPER_INK))

# -- everything together ------------------------------------------------------

def bar_colours(rows, mode, th, ts, bs, ah, as_, nudge):
    """For a bar over the wallpaper: surface, raised, dim, text, bright, chip, accent, red, yellow."""
    M = MODES[mode]
    # glass / base tone: dark mode a little lighter when tinted (so the hue shows),
    # light mode a little darker when tinted
    g1 = hls_rgb(th, M['glass_l'](ts), bs * (1.3 if mode == 'dark' else 1.1))
    chip = hls_rgb(th, M['chip_l'], bs * 0.9)
    strips = [edge_strip(rows, e) for e in ('top', 'bottom', 'left', 'right')]
    wall = max(map(bright_backdrop, strips), key=luminance) if mode == 'dark' \
        else min(map(dark_backdrop, strips), key=luminance)

    # Find the least glass opacity at which the dim text colours, moved toward
    # readable only as far as needed, keep contrast on a chip over the bar. The
    # highlight colour also sits on the focused-workspace chip (primary text at 25%).
    sats = dict(GREY_4=(th, bs * 0.75), GREY_3=(th, bs * 1.00), GREY_2=(th, bs * 1.00),
                WHITE=(ah, as_ * 0.50), ACCENT=(ah, as_))
    for step in range(0, 12):
        alpha = 0.30 + step * 0.05              # 0.30 .. 0.85
        bar = over(g1, alpha, wall)
        worst = over(chip, M['chip_alpha'][0 if luminance(wall) < 0.25 else 1], bar)
        L, ok = {}, True
        for name, (h, s) in sats.items():
            l0, lim, tgt = M[name]
            backs = [worst]
            if name == 'WHITE':
                backs.append(over(hls_rgb(th, L['GREY_4'], bs * 0.75), 0.25, bar))
            L[name], good = lightness_needed(h, s, l0, lim, tgt, backs)
            ok &= good
        if ok:
            break
    out = {k: hls_rgb(sats[g][0], L[g], sats[g][1]) for k, g in
           dict(raised='GREY_2', dim='GREY_3', text='GREY_4', bright='WHITE', accent='ACCENT').items()}
    # Status colours: soft, each just light (or dark) enough to read on the bar
    ns = 0.40 + 0.16 * ts
    for k in ('red', 'yellow'):
        l0, lim, tgt = M['NAMED']
        h = nudge(HUES[k])
        out[k] = hls_rgb(h, lightness_needed(h, ns, l0, lim, tgt, [worst])[0], ns)
    return dict(out, surface=g1, chip=chip)

# The bar's greys in light mode, on the paper: saturation of its text (glass x1.1)
BAR_PAPER_S = 0.36

HUES = dict(red=0.0, green=0.33, yellow=0.13, blue=0.6, magenta=0.83, cyan=0.5)

TERM_HUES = dict(HUES, green=0.24, cyan=0.47)   # sage and grey-teal instead of mint and aqua
TERM_NAMES = ('red', 'green', 'yellow', 'blue', 'magenta', 'cyan')

def terminal_colours(th, gs, ts, ah, as_, nudge):
    """Rex's dark scheme, and btop's in dark mode: OneDark's greys, a little darker, tinted th
    at saturation gs like the apps. Colours are muted, lightened only to stay readable."""
    g = lambda l, w: hls_rgb(th, l, gs * w)     # a grey
    bg = g(0.14, 1.0)
    rs = 0.20 + 0.06 * ts                       # colours' saturation: .20 (grey wall) .. .26
    def pigment(k, l0):
        h = nudge(TERM_HUES[k])
        return hls_rgb(h, lightness_needed(h, rs, l0, 0.80, 4.5, [bg])[0], rs)
    fg, bright = g(0.74, 0.5), hls_rgb(ah, 0.86, as_ * 0.3)
    return dict(
        ansi=[g(0.22, 0.9)] + [pigment(k, 0.56) for k in TERM_NAMES] + [fg]
           + [g(0.42, 0.7)] + [pigment(k, 0.65) for k in TERM_NAMES] + [bright],
        bg=bg, fg=fg, bright=bright, accent=hls_rgb(ah, 0.62, as_ * 0.5), select=g(0.25, 0.9),
        # for programs in the terminal: quieter lines and text, and the accent and each colour
        # in steps, from faint to strong
        line=g(0.30, 0.8), faint=g(0.46, 0.7),
        accents=[hls_rgb(ah, 0.45, as_ * 0.6), hls_rgb(ah, 0.62, as_ * 0.5), hls_rgb(ah, 0.76, as_ * 0.5)],
        accent_is_red=abs((ah + 0.5) % 1.0 - 0.5) < 0.07,
        pigment=pigment,
        shades=lambda k: [hls_rgb(nudge(TERM_HUES[k]), l, rs + 0.06) for l in (0.42, 0.56, 0.70)])

def terminal_light_colours(h, tone, ts, ah, as_, nudge):
    """Rex's light scheme, and btop's in light mode: the same paper as the apps, with dark
    ink. Colours are darkened just far enough to read on it, and a little richer, because dark
    muted colours look grey on a light ground. The same keys as terminal_colours."""
    g = lambda l, sat: hls_rgb(h, l, sat * tone)   # a grey on the paper
    bg = g(0.84, 0.45)
    rs = 0.30 + 0.10 * ts
    def pigment(k, l0, s=rs):
        hh = nudge(TERM_HUES[k])
        return hls_rgb(hh, lightness_needed(hh, s, l0, 0.12, 4.5, [bg])[0], s)
    fg = hls_rgb(h, lightness_needed(h, 0.35 * tone, 0.24, 0.06, 9.0, [bg])[0], 0.35 * tone)
    bright = g(0.10, 0.40)
    acs = as_ * 0.8
    return dict(
        ansi=[g(0.30, 0.28)] + [pigment(k, 0.45) for k in TERM_NAMES] + [g(0.66, 0.30)]
           + [g(0.44, 0.24)] + [pigment(k, 0.40, rs + 0.08) for k in TERM_NAMES] + [g(0.74, 0.36)],
        bg=bg, fg=fg, bright=bright, select=g(0.74, 0.40),
        accent=hls_rgb(ah, lightness_needed(ah, acs, 0.45, 0.20, 3.0, [bg])[0], acs),
        line=g(0.70, 0.30), faint=g(0.48, 0.22),
        accents=[hls_rgb(ah, 0.62, acs), hls_rgb(ah, 0.46, acs), hls_rgb(ah, 0.32, acs)],
        accent_is_red=abs((ah + 0.5) % 1.0 - 0.5) < 0.07,
        pigment=pigment,
        shades=lambda k: [hls_rgb(nudge(TERM_HUES[k]), l, rs + 0.08) for l in (0.62, 0.48, 0.34)])

def colours(image, mode):
    """mode: the current appearance, and bar the bar's colours for it. dark: grey after
    OneDark, lightly tinted; light: paper in a muted tone of the wallpaper (tone: its hue and
    saturation factor); both in catppuccin's slots (greys, named colours, the accent as
    lavender). terminal, terminal_light: Rex's two schemes, the same greys and paper."""
    rows = read_bmp(image)
    px = [p for r in rows for p in r]
    th, coherence, colourful = tint_hue(px)
    # tint strength 0..1: grey wallpapers stay grey, colourful ones tint the greys (dimly)
    ts = max(0.0, min(1.0, (colourful - 0.05) * 3.5)) * (0.6 + 0.4 * coherence)
    # how clearly tinted the greys and the paper are: also a faint tint counts, if it is the same
    # over the whole picture (a grey-blue Nordic wallpaper), where ts would still be 0
    tint = min(1.0, colourful / 0.08) * coherence ** 2
    bs = 0.04 + 0.52 * ts                       # saturation of the bar's tinted greys (0.04 .. 0.56)
    ah = accent_hue(px, th)
    as_ = 0.10 + 0.50 * min(1.0, ts * 1.4)      # accent saturation: 0.10 (grey) .. 0.60 (dim colour)
    h, k = paper_tone(th, tint)                 # from the tint itself: green may be sage here
    (th, keep_t), (ah, keep_a) = earthy(th), earthy(ah)   # no green: brown instead
    bs, as_ = bs * keep_t, as_ * keep_a
    gs = grey_saturation(tint) * keep_t
    def nudge(h):                               # named colours lean 20% toward the wallpaper's hue
        return h + 0.20 * (((th - h + 0.5) % 1.0) - 0.5) * ts
    grey, paper = (th, gs, ts, ah, as_, nudge), (h, k, ts, ah, as_, nudge)
    bar = bar_colours(rows, 'dark', th, ts, gs, ah, as_, nudge) if mode == 'dark' else \
        bar_colours(rows, 'light', h, ts, BAR_PAPER_S * k, ah, as_, nudge)
    return dict(mode=mode, tone=(h, k), dark=grey_palette(*grey), light=paper_palette(*paper), bar=bar,
                terminal=terminal_colours(*grey), terminal_light=terminal_light_colours(*paper))
