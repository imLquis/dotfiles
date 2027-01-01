#!/usr/bin/env python3
"""Turn a small BMP of the wallpaper into colour files for every app.

    themes.py <image.bmp> <out_dir> dark|light

The colours come from palette.py; here they only get each app's format. To add an app, write
a function for it, add its file to FILES, and put that file in its place in sync.sh.
Every app is on paper: palette.py's c['paper'] (and Rex's and the bar's colours) take the hue
of parchment() below, the paper of Zen's pages, so all of them are one paper. c['dark'] and
c['light'] are only the wallpaper's tinted greys that parchment() starts from.
Neovim and Zed share one palette in OneDark's slots, so code looks the same in both.
"""
import json, os, sys
from palette import colours, hexc, hls_rgb, over
import colorsys

NOTE = 'Generated from the wallpaper by wallpaper/themes.py. Do not edit: it is overwritten.'

def hx(c, alpha=''):
    return '#' + hexc(c) + alpha

def islet(c):
    bar = c['bar']
    names = ('surface', 'raised', 'dim', 'text', 'bright', 'red', 'yellow')
    return json.dumps(dict({k: hx(bar[k]) for k in names}, border=hx(bar['chip'], '26')), indent=2)

def borders(c):
    return '0xff' + hexc(c['bar']['accent'])

def rex(c, scheme='terminal'):
    t = c[scheme]
    out = ['# ' + NOTE] + ['palette = %d=%s' % (i, hx(x)) for i, x in enumerate(t['ansi'])]
    out += ['%s = %s' % (k, hx(t[v])) for k, v in (
        ('background', 'bg'), ('foreground', 'fg'), ('cursor-color', 'accent'), ('cursor-text', 'bg'),
        ('selection-background', 'select'), ('selection-foreground', 'bright'))]
    return '\n'.join(out)

def btop(c):
    """In the terminal's own colours for the current appearance, so btop looks like a part of
    it. Graphs of load climb from the accent to red, so only something busy stands out; to
    yellow if the accent is red."""
    t = c['terminal' if c['mode'] == 'dark' else 'terminal_light']
    low, mid, high = t['accents']
    warm, hot = t['pigment']('yellow', 0.62), t['pigment']('red', 0.62)
    if t['accent_is_red']:
        hot = t['pigment']('yellow', 0.74)
    single = dict(main_bg=t['bg'], main_fg=t['fg'], title=t['bright'], hi_fg=high, selected_bg=t['select'],
                  selected_fg=t['bright'], inactive_fg=t['faint'], graph_text=t['faint'], meter_bg=t['select'],
                  proc_misc=mid, cpu_box=t['line'], mem_box=t['line'], net_box=t['line'], proc_box=t['line'],
                  div_line=t['select'], proc_pause_bg=hot, proc_follow_bg=mid, proc_banner_bg=t['select'],
                  proc_banner_fg=t['bright'], followed_bg=t['select'], followed_fg=t['bright'])
    ramps = dict(cpu=[low, mid, hot], temp=[low, warm, hot], process=[mid, warm, hot], used=[low, mid, hot],
                 available=t['accents'], free=t['shades']('green'), cached=t['shades']('blue'),
                 download=t['shades']('cyan'), upload=t['shades']('magenta'))
    out = ['# ' + NOTE] + ['theme[%s]="%s"' % (k, hx(v)) for k, v in single.items()]
    out += ['theme[%s_%s]="%s"' % (k, part, hx(v)) for k, ramp in ramps.items()
            for part, v in zip(('start', 'mid', 'end'), ramp)]
    return '\n'.join(out)

def obsidian(c):
    """A CSS snippet for the AnuPpuccin theme: the paper's colours as the --ctp-custom-* that
    Style Settings normally sets, for both appearances, with a selector that wins over Style
    Settings' own (body.theme-*.css-settings-manager). They win over any flavour picked. On
    top: paper-coloured card shadows and a highlighter that shows on tan paper."""
    rgbv = lambda x: ', '.join(str(round(max(0.0, min(1.0, v)) * 255)) for v in x)
    css = ['/* ' + NOTE,
           '   Desktop only: the phone (body.is-mobile) keeps its Style Settings colours.',
           '   Turn it off in Settings > Appearance > CSS snippets to get your own colours back. */']
    for mode in ('dark', 'light'):
        p = c['paper'][mode]
        css.append('html body.theme-%s.css-settings-manager:not(.is-mobile), html body.theme-%s:not(.is-mobile) {' % (mode, mode))
        css += ['  --ctp-custom-%s: %s;' % (k, rgbv(v)) for k, v in p.items()]
        css += ['  --ctp-accent: var(--ctp-lavender);',
                # a shadow in the ink's colour: brown on tan paper, near black under umber
                '  --paper-shadow: %s;' % rgbv(p['text'] if mode == 'light' else p['crust']),
                '  --paper-shadow-alpha: %s;' % ('0.09' if mode == 'light' else '0.45'),
                # a highlighter: pale ochre, as the paper's yellow is a dark ink in light mode
                '  --text-highlight-bg: rgba(%s, %s);' % ((rgbv(hls_rgb(0.12, 0.58, 0.80)), '0.40') if mode == 'light'
                                                        else (rgbv(hls_rgb(0.12, 0.55, 0.55)), '0.28')),
                '}']
    css += ['/* Paper: the cards of the card layout lie on the desk (crust) like sheets, with a soft',
            '   shadow in the ink\'s colour instead of a grey one. */',
            'body.anp-card-layout.anp-card-shadows:not(.is-mobile) .workspace-split .workspace-leaf-content,',
            'body.anp-card-layout.anp-card-shadows.anp-card-layout-actions:not(.is-mobile) .side-dock-actions,',
            'body.anp-card-layout.anp-card-shadows.anp-card-layout-filebrowser:not(.is-mobile) .workspace-split .workspace-leaf-content[data-type=file-explorer] {',
            '  box-shadow: 0 1px 2px rgba(var(--paper-shadow), var(--paper-shadow-alpha)),',
            '              0 4px 12px rgba(var(--paper-shadow), calc(var(--paper-shadow-alpha) * 0.6)) !important;',
            '}']
    return '\n'.join(css)

def zen(c):
    """The --canvas-* colours that the Zen userChrome.css uses, on paper: umber, or tan paper
    while Zen is light. Loaded live into every Zen window by the local Sine mod "wallpaper-sync"."""
    def block(p, pad):
        veil = ', '.join(str(round(x * 255)) for x in p['base'])
        return [pad + '--canvas-%s: %s;' % (k, hx(v)) for k, v in p.items()] + [pad + '--canvas-veil: rgba(%s, 0.86);' % veil]
    css = ['/* ' + NOTE + ' */', ':root {'] + block(c['paper']['dark'], '  ') + ['}',
           '@media (prefers-color-scheme: light) {', '  :root {'] + block(c['paper']['light'], '    ') + ['  }']
    return '\n'.join(css + ['}'])

# -- parchment: Zen's web pages (Dark Reader) and its own pages ----------------

def parchment(c):
    """Parchment for both appearances: a paper whose hue leans a little toward the wallpaper's
    tint but stays between reddish tan and gold, with ink on it. Each is (hue, lightness,
    saturation) in HLS, so the look stays parchment on any wallpaper."""
    th, _, sat = colorsys.rgb_to_hls(*c['light']['base'])
    strength = max(0.0, min(1.0, (sat - 0.04) / 0.28))        # 0 on a grey wallpaper, 1 on a colourful one
    paper = 0.105                                            # parchment's hue
    lean = (((th - paper + 0.5) % 1.0) - 0.5) * 0.35 * strength
    h = paper + max(-0.025, min(0.02, lean))
    a = h - 0.03                                             # the accent: rust on light paper, amber on dark
    light = dict(bg=(h, 0.84, 0.45), box=(h, 0.88, 0.45), alt=(h, 0.80, 0.40), hover=(h, 0.76, 0.38),
                 press=(h, 0.71, 0.34), border=(h, 0.66, 0.28), text=(h, 0.17, 0.35), dim=(h, 0.34, 0.22),
                 accent=(a, 0.31, 0.55), accent_hover=(a, 0.26, 0.55), on_accent=(h, 0.92, 0.45))
    dark = dict(bg=(h, 0.13, 0.24), box=(h, 0.17, 0.22), alt=(h, 0.10, 0.24), hover=(h, 0.21, 0.20),
                press=(h, 0.25, 0.18), border=(h, 0.31, 0.16), text=(h, 0.80, 0.38), dim=(h, 0.62, 0.20),
                accent=(a, 0.62, 0.55), accent_hover=(a, 0.70, 0.55), on_accent=(h, 0.12, 0.24))
    rgb = lambda p: {k: hls_rgb(*v) for k, v in p.items()}
    return dict(light=rgb(light), dark=rgb(dark))

def darkreader(c):
    """Dark Reader's colours in Zen: parchment on every web page, light or dark, whatever the
    site's own colours, forced onto every site (its own dark-site list, your disabled sites and
    its per-site themes included). Dark Reader switches between the two with macOS. The local
    Sine mod "wallpaper-sync" (darkreader-sync.sys.mjs) writes these into Dark Reader and
    restarts it."""
    p = parchment(c)
    return json.dumps({
        'note': NOTE,
        'force': True,      # every site: "/.*/" in enabledFor, per-site themes recoloured too
        'settings': {'enabled': True, 'enabledByDefault': True, 'detectDarkTheme': False,
                     'enableForPDF': True, 'enableForProtectedPages': True,
                     'automation': {'enabled': True, 'mode': 'system', 'behavior': 'Scheme'}},
        'theme': {'engine': 'dynamicTheme', 'brightness': 100, 'contrast': 100, 'sepia': 10, 'grayscale': 0,
                  'lightSchemeBackgroundColor': hx(p['light']['bg']),
                  'lightSchemeTextColor': hx(p['light']['text']),
                  'darkSchemeBackgroundColor': hx(p['dark']['bg']),
                  'darkSchemeTextColor': hx(p['dark']['text']),
                  'selectionColor': 'auto', 'scrollbarColor': 'auto'},
    }, indent=2)

# Zen's own pages use Firefox's design tokens; these are set to the parchment's --pp-* colours.
ZEN_PAGE_TOKENS = {
    'background-color-canvas': 'bg', 'background-color-box': 'box', 'background-color-box-info': 'alt',
    'background-color-list-item-hover': 'hover', 'table-row-background-color': 'box',
    'table-row-background-color-alternate': 'alt', 'text-color': 'text', 'text-color-deemphasized': 'dim',
    'border-color': 'border', 'border-color-card': 'border', 'border-color-deemphasized': 'border',
    'border-color-interactive': 'dim', 'button-background-color': 'alt', 'button-background-color-hover': 'hover',
    'button-background-color-active': 'press', 'button-text-color': 'text', 'color-accent-primary': 'accent',
    'color-accent-primary-hover': 'accent_hover', 'color-accent-primary-active': 'accent_hover',
    'button-text-color-primary': 'on_accent', 'focus-outline-color': 'accent', 'link-color': 'accent',
    'link-color-hover': 'accent_hover', 'link-color-active': 'accent_hover', 'link-color-visited': 'accent',
    'in-content-page-background': 'bg', 'in-content-page-color': 'text', 'in-content-box-background': 'box',
    'newtab-background-color': 'bg', 'newtab-background-color-secondary': 'box',
    'newtab-text-primary-color': 'text', 'newtab-text-secondary-color': 'dim',
    'newtab-element-hover-color': 'hover', 'newtab-element-active-color': 'press',
    'newtab-primary-action-background': 'accent',
}

def zen_pages(c):
    """Parchment on Zen's own pages (settings, add-ons, new tab, reader view, error pages, the
    rest of about:), matching the web pages. Only about: pages, and never about:blank or
    about:srcdoc, which are also the empty frames inside web pages. Loaded as a user stylesheet,
    and reloaded when it changes, by the local Sine mod "wallpaper-sync" (darkreader-sync.sys.mjs)."""
    p = parchment(c)
    block = lambda mode, pad: [pad + '--pp-%s: %s;' % (k.replace('_', '-'), hx(v)) for k, v in p[mode].items()]
    css = ['/* ' + NOTE + ' */', '@-moz-document regexp("about:(?!blank|srcdoc).*") {', '  :root {']
    css += block('light', '    ') + ['  }', '  @media (prefers-color-scheme: dark) {', '    :root {']
    css += block('dark', '      ') + ['    }', '  }', '  :root {']
    css += ['    --%s: var(--pp-%s) !important;' % (t, v.replace('_', '-')) for t, v in ZEN_PAGE_TOKENS.items()]
    css += ['  }',
            '  html, body { background-color: var(--pp-bg) !important; color: var(--pp-text) !important; }',
            '  ::selection { background-color: var(--pp-accent) !important; color: var(--pp-on-accent) !important; }',
            '  /* reader view: parchment whichever reader theme is picked */',
            '  body.light, body.dark, body.sepia, body.gray, body.contrast, body.custom, body.hcm {',
            '    --main-background: var(--pp-bg) !important; --main-foreground: var(--pp-text) !important;',
            '    --link-foreground: var(--pp-accent) !important; --visited-link-foreground: var(--pp-accent-hover) !important;',
            '  }',
            '}']
    return '\n'.join(css)

def vesktop(c):
    """The Vesktop theme "Wallpaper": vesktop.css (the look, on top of midnight) with the
    colours of both appearances as --wp-*; the light ones apply while macOS is light."""
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'vesktop.css'), encoding='utf-8') as f:
        template = f.read()
    block = lambda p, pad: [pad + '--wp-%s: %s;' % (k, hx(v)) for k, v in p.items()]
    css = ['/* ' + NOTE + ' */', ':root {'] + block(c['paper']['dark'], '    ') + ['}',
           '@media (prefers-color-scheme: light) {', '    :root {'] + block(c['paper']['light'], '        ') + ['    }', '}']
    return template.rstrip() + '\n' + '\n'.join(css)

# -- code editors -------------------------------------------------------------

def onedark(c, mode='dark'):
    p, bg = c['paper'][mode], c['paper'][mode]['base']
    one = dict(black=p['crust'], bg_d=p['mantle'], bg0=bg, bg1=p['surface0'], bg2=p['surface1'],
               bg3=p['surface2'], fg=p['subtext1'], grey=p['overlay1'], light_grey=p['overlay2'],
               red=p['red'], orange=p['peach'], yellow=p['yellow'], green=p['green'], cyan=p['teal'],
               blue=p['blue'], purple=p['mauve'], bg_blue=p['lavender'], bg_yellow=p['yellow'])
    def dark(x):
        h, _, s = colorsys.rgb_to_hls(*x)
        return hls_rgb(h, 0.36 if mode == 'dark' else 0.30, s)
    one.update({'dark_' + k: dark(one[k]) for k in ('red', 'yellow', 'cyan', 'purple')})
    one.update(diff_add=over(one['green'], 0.16, bg), diff_delete=over(one['red'], 0.16, bg),
               diff_change=over(one['blue'], 0.16, bg), diff_text=over(one['blue'], 0.32, bg))
    return one

def nvim(c):
    """Palettes for onedark.nvim, see nvim/lua/plugins/colorscheme.lua: dark for background=dark,
    light for background=light, and mode, the one macOS shows now."""
    out = ['-- ' + NOTE, 'return {', '  mode = "%s",' % c['mode']]
    for mode in ('dark', 'light'):
        out += ['  %s = {' % mode] + ['    %s = "%s",' % (k, hx(v)) for k, v in onedark(c, mode).items()] + ['  },']
    return '\n'.join(out + ['}'])

def zed(c):
    """The themes "Wallpaper" (dark) and "Wallpaper Light", after One Dark Pro Glass: blurred
    paper, without hard borders. Zed switches between them with
    "theme": {"mode": "system", "dark": "Wallpaper", "light": "Wallpaper Light"}."""
    themes = [zed_theme(c, 'dark'), zed_theme(c, 'light')]
    return json.dumps({'$schema': 'https://zed.dev/schema/themes/v0.2.0.json', 'name': 'Wallpaper',
                       'author': NOTE, 'themes': themes}, indent=2)

def zed_theme(c, mode):
    dark = mode == 'dark'
    t, accent = c['terminal' if dark else 'terminal_light'], hx(c['paper'][mode]['lavender'])
    one = onedark(c, mode)
    o = {k: hx(v) for k, v in one.items()}
    clear = '#00000000'
    wash = '#ffffff' if dark else o['fg']       # what panels and tabs are lifted with, faintly
    ui = {
        'background.appearance': 'blurred', 'background': o['black'] + 'dd' if dark else o['bg0'] + 'e8',
        'surface.background': o['bg_d'], 'elevated_surface.background': o['bg0'],
        'status_bar.background': (o['black'] if dark else o['bg_d']) + 'aa',
        'title_bar.background': (o['black'] if dark else o['bg_d']) + 'aa',
        'toolbar.background': clear, 'tab_bar.background': wash + '05', 'panel.background': wash + '08',
        'tab.inactive_background': clear, 'tab.active_background': wash + '0f',
        'border': clear, 'border.variant': clear, 'border.transparent': clear, 'border.disabled': clear,
        'border.focused': accent + '33', 'border.selected': accent + '33',
        'element.background': o['bg1'], 'element.hover': o['bg1'], 'element.selected': o['bg2'],
        'ghost_element.hover': o['bg1'], 'ghost_element.selected': o['bg2'],
        'drop_target.background': accent + '22', 'search.match_background': o['orange'] + '44',
        'text': o['fg'], 'text.muted': o['light_grey'], 'text.placeholder': o['grey'],
        'text.disabled': o['grey'], 'text.accent': accent, 'link_text.hover': accent,
        'icon': o['fg'], 'icon.muted': o['light_grey'], 'icon.placeholder': o['grey'],
        'icon.disabled': o['grey'], 'icon.accent': accent,
        'scrollbar.thumb.background': o['bg3'] + '80', 'scrollbar.thumb.hover_background': o['bg3'],
        'scrollbar.thumb.border': clear, 'scrollbar.track.background': clear, 'scrollbar.track.border': clear,
        'editor.foreground': o['fg'], 'editor.background': clear, 'editor.gutter.background': clear,
        'editor.active_line.background': wash + '06', 'editor.line_number': o['grey'],
        'editor.active_line_number': accent, 'editor.invisible': o['bg3'],
        'editor.wrap_guide': o['bg1'], 'editor.active_wrap_guide': o['bg2'],
        'editor.document_highlight.read_background': o['bg3'] + '70',
        'editor.document_highlight.write_background': o['bg3'] + '70',
        'editor.document_highlight.bracket_background': accent + '40',
        'terminal.background': clear, 'terminal.foreground': hx(t['fg']),
        'terminal.bright_foreground': hx(t['bright']), 'terminal.dim_foreground': hx(t['faint']),
        'predictive': o['grey'], 'hidden': o['grey'], 'ignored': o['grey'], 'unreachable': o['grey'],
    }
    for n, name in enumerate(('black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white')):
        ui['terminal.ansi.' + name] = hx(t['ansi'][n])
        ui['terminal.ansi.bright_' + name] = hx(t['ansi'][n + 8])
    states = dict(created='green', success='green', modified='yellow', renamed='blue', info='blue',
                  hint='light_grey', warning='orange', conflict='orange', deleted='red', error='red')
    for k, slot in states.items():
        ui.update({k: o[slot], k + '.background': hx(over(one[slot], 0.14, one['bg_d'])), k + '.border': o[slot] + '55'})
    # which part of the code gets which colour: as in One Dark Pro Glass
    code = dict(grey='comment comment.doc', orange='attribute boolean constant number',
                red='constructor property string.regex string.special string.special.symbol tag variable '
                    'punctuation.list_marker title',
                fg='embedded operator punctuation punctuation.bracket punctuation.delimiter',
                purple='emphasis emphasis.strong keyword', cyan='enum string.escape',
                blue='function link_text link_uri variant', green='string text.literal',
                yellow='type variable.special')
    syntax = {name: {'color': o[slot]} for slot, names in code.items() for name in names.split()}
    syntax['predictive'] = {'color': o['grey'], 'font_style': 'italic'}
    syntax['emphasis.strong']['font_weight'] = 700
    ui['accents'] = [o[k] for k in ('blue', 'purple', 'cyan', 'yellow', 'green', 'red')]
    ui['players'] = [{'cursor': x, 'background': x, 'selection': x + '40'}
                     for x in [accent] + [o[k] for k in ('red', 'orange', 'purple', 'cyan', 'yellow', 'green')]]
    ui['syntax'] = syntax
    return {'name': 'Wallpaper' if dark else 'Wallpaper Light', 'appearance': mode, 'style': ui}

FILES = {'islet.json': islet, 'borders': borders, 'rex-wallpaper': rex,
         'rex-wallpaper-light': lambda c: rex(c, 'terminal_light'), 'btop.theme': btop,
         'obsidian.css': obsidian, 'zen.css': zen, 'nvim.lua': nvim, 'zed.json': zed,
         'vesktop.css': vesktop, 'darkreader.json': darkreader,
         'zen-pages.css': zen_pages}

def paper_hue(c):
    """The hue of parchment()'s paper, for palette.py to put every app on."""
    return colorsys.rgb_to_hls(*parchment(c)['light']['bg'])[0]

def main():
    image, out, mode = sys.argv[1:4]
    c = colours(image, mode, paper_hue)
    for name, write in FILES.items():
        with open(os.path.join(out, name + '.new'), 'w', encoding='utf-8') as f:
            f.write(write(c) + '\n')
        os.replace(f.name, os.path.join(out, name))     # whole, so no app reads half a file

if __name__ == '__main__':
    main()
