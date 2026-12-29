#!/usr/bin/env python3
"""Turn a small BMP of the wallpaper into a SketchyBar theme, a rex theme and an
Obsidian (AnuPpuccin) snippet and Zen browser colours.

    wallpalette.py <image.bmp> <out_dir> [top|bottom|left|right] [dark|light]

Writes <out_dir>/wallpaper_colors.sh (sourced by themes/auto.sh) and
<out_dir>/rex-wallpaper (a Ghostty-format colour scheme rex can import).
Pure standard library, so no pip installs: wallsync.sh makes the BMP with sips.

How the colours are chosen
  * Tint: the wallpaper's hue, weighted by how colourful each pixel is, so even a
    faintly blue or warm picture gives a faintly blue or warm bar. How strong the
    tint is follows how colourful the wallpaper is, and it always stays dim.
  * Accent: the most colourful area of the wallpaper (or the tint, if none stands out).
  * Readability: the strip of wallpaper the bar sits on (the third argument) is
    measured. The bar's glass gets just enough opacity (GLASS_ALPHA) and the text
    just enough lightness to keep contrast against the brightest part of that strip,
    with a chip on top as the worst case: primary text 6:1, secondary 4.5:1.
  * Appearance (fourth argument): dark mode gives dark glass with light text,
    light mode light glass with dark text, measured against the darker part of
    the strip instead. The rex scheme stays dark either way.
"""
import colorsys, math, os, struct, sys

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
    """Pixels of the wallpaper under the bar (about the outer 8%)."""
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
    'dark': dict(glass_l=lambda ts: 0.09 + 0.05 * ts, chip_l=0.80, chip_alpha=(0.19, 0.12),
                 GREY_4=(0.80, 0.94, 6.0), GREY_3=(0.58, 0.85, 4.5), GREY_2=(0.34, 0.65, 2.2),
                 WHITE=(0.90, 0.97, 7.0), ACCENT=(0.64, 0.86, 4.5), NAMED=(0.64, 0.84, 4.5)),
    'light': dict(glass_l=lambda ts: 0.93 - 0.05 * ts, chip_l=0.30, chip_alpha=(0.10, 0.08),
                  GREY_4=(0.24, 0.05, 6.0), GREY_3=(0.42, 0.15, 4.5), GREY_2=(0.64, 0.35, 2.2),
                  WHITE=(0.14, 0.03, 7.0), ACCENT=(0.40, 0.18, 4.5), NAMED=(0.40, 0.18, 4.5)),
}

# -- Obsidian (AnuPpuccin) ----------------------------------------------------

# Catppuccin's named colours as (hue, saturation factor, lightness offset). Lavender
# is the wallpaper's accent (it is the vault's accent, heading, bold and italic colour).
CTP_NAMED = dict(rosewater=(0.03, 0.55, 0.10), flamingo=(0.00, 0.65, 0.06), pink=(0.90, 0.85, 0.02),
                 mauve=(0.76, 0.85, 0.00), red=(0.98, 1.00, 0.00), maroon=(0.99, 0.80, -0.02),
                 peach=(0.06, 1.00, 0.02), yellow=(0.12, 1.00, 0.04), green=(0.27, 0.85, 0.00),
                 teal=(0.46, 0.85, 0.00), sky=(0.53, 0.85, 0.04), sapphire=(0.55, 0.90, -0.02),
                 blue=(0.61, 0.90, 0.00))

# Per appearance: lightness of each grey (crust .. text), saturation of the
# backgrounds and text as a share of the tint, and contrast targets on the base.
CTP_MODES = {
    'dark': dict(L=dict(crust=0.055, mantle=0.075, base=0.095, surface0=0.135, surface1=0.175,
                        surface2=0.225, overlay0=0.40, overlay1=0.47, overlay2=0.54,
                        subtext0=0.66, subtext1=0.75, text=0.86),
                 named_l=(0.68, 0.90), accent_l=(0.74, 0.92), lighter=True),
    'light': dict(L=dict(crust=0.86, mantle=0.90, base=0.94, surface0=0.87, surface1=0.82,
                         surface2=0.77, overlay0=0.60, overlay1=0.53, overlay2=0.46,
                         subtext0=0.38, subtext1=0.30, text=0.18),
                  named_l=(0.44, 0.20), accent_l=(0.42, 0.18), lighter=False),
}

def ctp_palette(mode, th, ts, bs, ah, as_, nudge):
    M = CTP_MODES[mode]
    bg_s = min(bs, 0.32)                       # tinted, but never a loud background
    fg_s = min(bs * 0.5, 0.22)
    pal = {}
    for k, l in M['L'].items():
        s = bg_s if k.startswith(('crust', 'mantle', 'base', 'surface')) else \
            (bg_s * 0.6 if k.startswith('overlay') else fg_s)
        pal[k] = hls_rgb(th, l, s)
    base = pal['base']
    ns = 0.45 + 0.20 * ts                      # named colours: soft, a bit richer on colourful walls
    for k, (h, sf, dl) in CTP_NAMED.items():
        hh = nudge(h)
        l0, lim = M['named_l']
        l, _ = lightness_needed(hh, ns * sf, l0 + (dl if M['lighter'] else -dl), lim, 4.5, [base])
        pal[k] = hls_rgb(hh, l, ns * sf)
    acc_s = as_ + 0.35 * min(1.0, ts * 2)     # as colourful as the wallpaper: grey wall, grey accent
    l0, lim = M['accent_l']
    l, _ = lightness_needed(ah, acc_s, l0, lim, 6.0, [base])
    pal['lavender'] = hls_rgb(ah, l, acc_s)
    return pal

def obsidian_css(th, ts, bs, ah, as_, nudge):
    """A CSS snippet for the AnuPpuccin theme: sets the --ctp-custom-* colours that
    Style Settings normally sets, for both appearances, with a selector that wins
    over Style Settings' own (body.theme-*.css-settings-manager)."""
    rgbv = lambda c: ', '.join(str(round(max(0.0, min(1.0, x)) * 255)) for x in c)
    css = ['/* Generated by wallsync.sh (sketchybar/plugins/wallpalette.py) from the current',
           '   wallpaper. Do not edit: it is overwritten on every wallpaper change.',
           '   Desktop only: the phone (body.is-mobile) keeps its Style Settings colours.\n   Turn it off in Settings > Appearance > CSS snippets to get your own colours back. */']
    for mode in ('dark', 'light'):
        pal = ctp_palette(mode, th, ts, bs, ah, as_, nudge)
        css.append('html body.theme-%s.css-settings-manager:not(.is-mobile), html body.theme-%s:not(.is-mobile) {' % (mode, mode))
        css += ['  --ctp-custom-%s: %s;' % (k, rgbv(v)) for k, v in pal.items()]
        css.append('  --ctp-accent: var(--ctp-lavender);')
        css.append('}')
    return css

def zen_css(th, ts, bs, ah, as_, nudge):
    """The --canvas-* colours that the Zen userChrome.css uses (always dark), loaded
    live into every Zen window by the local Sine mod "wallpaper-sync"."""
    pal = ctp_palette('dark', th, ts, bs, ah, as_, nudge)
    css = ['/* Generated by wallsync.sh (sketchybar/plugins/wallpalette.py) from the current',
           '   wallpaper. Do not edit: it is overwritten on every wallpaper change. */',
           ':root {']
    css += ['  --canvas-%s: #%s;' % (k, hexc(v)) for k, v in pal.items()]
    css.append('  --canvas-veil: rgba(%s, 0.86);' % ', '.join(str(round(c * 255)) for c in pal['base']))
    css.append('}')
    return css

def main():
    img, out = sys.argv[1], sys.argv[2]
    edge = sys.argv[3] if len(sys.argv) > 3 else 'top'
    mode = sys.argv[4] if len(sys.argv) > 4 and sys.argv[4] in MODES else 'dark'
    M = MODES[mode]
    rows = read_bmp(img)
    px = [p for r in rows for p in r]

    th, coherence, colourful = tint_hue(px)
    # tint strength 0..1: grey wallpapers stay grey, colourful ones tint the greys (dimly)
    ts = max(0.0, min(1.0, (colourful - 0.05) * 3.5)) * (0.6 + 0.4 * coherence)
    bs = 0.04 + 0.52 * ts                       # saturation of the tinted greys (0.04 .. 0.56)
    ah = accent_hue(px, th)
    as_ = 0.10 + 0.50 * min(1.0, ts * 1.4)      # accent saturation: 0.10 (grey) .. 0.60 (dim colour)

    # glass / base tone: dark mode a little lighter when tinted (so the hue shows),
    # light mode a little darker when tinted
    g1 = hls_rgb(th, M['glass_l'](ts), bs * (1.3 if mode == 'dark' else 1.1))
    chip_bg = hls_rgb(th, M['chip_l'], bs * 0.9)
    backdrop_wall = bright_backdrop(edge_strip(rows, edge)) if mode == 'dark' \
        else dark_backdrop(edge_strip(rows, edge))

    # Find the least glass opacity at which the dim text colours, moved toward
    # readable only as far as needed, keep contrast on a chip over the bar. The
    # highlight colour also sits on the focused-workspace chip (primary text at 25%).
    sats = dict(GREY_4=(th, bs * 0.75), GREY_3=(th, bs * 1.00), GREY_2=(th, bs * 1.00),
                WHITE=(ah, as_ * 0.50), ACCENT=(ah, as_))
    chosen = None
    for step in range(0, 12):
        alpha = 0.30 + step * 0.05              # 0.30 .. 0.85
        bar = over(g1, alpha, backdrop_wall)
        chip_alpha = M['chip_alpha'][0] if luminance(backdrop_wall) < 0.25 else M['chip_alpha'][1]
        worst = over(chip_bg, chip_alpha, bar)
        result, ok = {}, True
        for name, (h, s) in sats.items():
            l0, lim, tgt = M[name]
            backs = [worst]
            if name == 'WHITE':
                g4_guess = hls_rgb(th, result['GREY_4'], bs * 0.75)
                backs.append(over(g4_guess, 0.25, bar))
            l, good = lightness_needed(h, s, l0, lim, tgt, backs)
            result[name] = l
            ok &= good
        chosen = (alpha, chip_alpha, result, worst)
        if ok:
            break
    alpha, chip_alpha, L, worst = chosen

    g4 = hls_rgb(th, L['GREY_4'], bs * 0.75)
    g3 = hls_rgb(th, L['GREY_3'], bs * 1.00)
    g2 = hls_rgb(th, L['GREY_2'], bs * 1.00)
    white = hls_rgb(ah, L['WHITE'], as_ * 0.50)
    acc = hls_rgb(ah, L['ACCENT'], as_)

    # Status colours (battery, cpu, ...): soft, nudged 20% toward the wallpaper's hue,
    # each just light (or dark) enough to read on the bar.
    hues = dict(RED=0.0, ORANGE=0.07, YELLOW=0.13, GREEN=0.33, CYAN=0.5, BLUE=0.6, MAGENTA=0.83)
    ns = 0.40 + 0.16 * ts
    def nudge(h):
        d = ((th - h + 0.5) % 1.0) - 0.5
        return h + 0.20 * d * ts
    named = {}
    for k, v in hues.items():
        l0, lim, tgt = M['NAMED']
        l, _ = lightness_needed(nudge(v), ns, l0, lim, tgt, [worst])
        named[k] = hls_rgb(nudge(v), l, ns)

    a = lambda x: '%02x' % round(x * 255)
    sh = ['#!/bin/bash',
          '# Generated by wallsync.sh from the current wallpaper. Do not edit:',
          '# it is overwritten on every wallpaper or light/dark mode change.',
          '# %s mode, tint %.2f, glass %d%%, text contrast on a chip %.1f:1 (primary) %.1f:1 (secondary)'
          % (mode, ts, round(alpha * 100), contrast(g4, worst), contrast(g3, worst)),
          'export APPEARANCE=%s' % mode,
          'export GLASS_ALPHA=%s' % a(alpha),
          'export BAR_COLOR=0x%s%s' % (a(alpha), hexc(g1)),
          'export ITEM_BG_COLOR=0x%s%s' % (a(chip_alpha), hexc(chip_bg)),
          'export ACCENT_COLOR=0xff%s' % hexc(acc),
          'export BAR_BORDER_COLOR=0x26%s' % hexc(chip_bg),
          'export BRACKET_BORDER_COLOR=0x1f%s' % hexc(chip_bg),
          'export GREY_1=0xff%s' % hexc(g1),
          'export GREY_2=0xff%s' % hexc(g2),
          'export GREY_3=0xff%s' % hexc(g3),
          'export GREY_4=0xff%s' % hexc(g4),
          'export WHITE=0xff%s' % hexc(white)]
    sh += ['export ACC_%s=0xff%s' % (k, hexc(v)) for k, v in named.items()]

    # rex / Ghostty scheme: always a dark terminal (opaque background), whatever the
    # macOS appearance, so it uses its own fixed lightnesses with the wallpaper's tint.
    # Darker and greyer than the bar's colours, to sit with the muted Neovim palette
    # (nvim/lua/config/muted_palette.lua); accents are lightened only to stay readable.
    bg = hls_rgb(th, 0.05, bs * 0.9)
    rs = 0.23 + 0.07 * ts                       # accent saturation: .23 (grey wall) .. .30
    rhues = dict(hues, GREEN=0.24, CYAN=0.47)   # sage and grey-teal instead of mint and aqua
    def pigment(k, l0):
        h = nudge(rhues[k])
        l, _ = lightness_needed(h, rs, l0, 0.80, 4.5, [bg])
        return hls_rgb(h, l, rs)
    names = ('RED', 'GREEN', 'YELLOW', 'BLUE', 'MAGENTA', 'CYAN')
    r_fg, r_white = hls_rgb(th, 0.76, bs * 0.6), hls_rgb(ah, 0.86, as_ * 0.4)
    r_acc, r_sel = hls_rgb(ah, 0.62, as_ * 0.6), hls_rgb(th, 0.22, bs * 0.9)
    ansi = [hls_rgb(th, 0.13, bs * 0.9)] + [pigment(k, 0.56) for k in names] + [r_fg]
    bright = [hls_rgb(th, 0.38, bs * 0.7)] + [pigment(k, 0.65) for k in names] + [r_white]
    gh = ['# rex / Ghostty colour scheme generated from the current wallpaper by wallsync.sh']
    gh += ['palette = %d=#%s' % (i, hexc(c)) for i, c in enumerate(ansi + bright)]
    gh += ['background = #' + hexc(bg), 'foreground = #' + hexc(r_fg), 'cursor-color = #' + hexc(r_acc),
           'cursor-text = #' + hexc(bg), 'selection-background = #' + hexc(r_sel),
           'selection-foreground = #' + hexc(r_white)]

    ob = obsidian_css(th, ts, bs, ah, as_, nudge)
    zn = zen_css(th, ts, bs, ah, as_, nudge)

    os.makedirs(out, exist_ok=True)
    for name, lines in (('wallpaper_colors.sh', sh), ('rex-wallpaper', gh),
                        ('obsidian-wallpaper.css', ob), ('zen-wallpaper.css', zn)):
        tmp = os.path.join(out, name + '.tmp')
        with open(tmp, 'w') as f:
            f.write('\n'.join(lines) + '\n')
        os.replace(tmp, os.path.join(out, name))
    print('%s, tint %.2f, accent #%s, glass %d%%, text %.1f:1'
          % (mode, ts, hexc(acc), round(alpha * 100), contrast(g4, worst)))

if __name__ == '__main__':
    main()
