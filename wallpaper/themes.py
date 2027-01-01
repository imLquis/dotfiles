#!/usr/bin/env python3
"""Turn a small BMP of the wallpaper into colour files for every app.

    themes.py <image.bmp> <out_dir> dark|light

The colours come from palette.py; here they only get each app's format. To add an app, write
a function for it, add its file to FILES, and put that file in its place in sync.sh.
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
    """In the terminal's own colours, so btop looks like a part of it. Graphs of load climb
    from the accent to red, so only something busy stands out; to yellow if the accent is red."""
    t = c['terminal']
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
    """A CSS snippet for the AnuPpuccin theme: sets the --ctp-custom-* colours that Style
    Settings normally sets, for both appearances, with a selector that wins over Style
    Settings' own (body.theme-*.css-settings-manager)."""
    rgbv = lambda x: ', '.join(str(round(max(0.0, min(1.0, v)) * 255)) for v in x)
    css = ['/* ' + NOTE,
           '   Desktop only: the phone (body.is-mobile) keeps its Style Settings colours.',
           '   Turn it off in Settings > Appearance > CSS snippets to get your own colours back. */']
    for mode in ('dark', 'light'):
        css.append('html body.theme-%s.css-settings-manager:not(.is-mobile), html body.theme-%s:not(.is-mobile) {' % (mode, mode))
        css += ['  --ctp-custom-%s: %s;' % (k, rgbv(v)) for k, v in c[mode].items()]
        css += ['  --ctp-accent: var(--ctp-lavender);', '}']
    return '\n'.join(css)

def zen(c):
    """The --canvas-* colours that the Zen userChrome.css uses (always dark), loaded live into
    every Zen window by the local Sine mod "wallpaper-sync"."""
    p = c['dark']
    css = ['/* ' + NOTE + ' */', ':root {'] + ['  --canvas-%s: %s;' % (k, hx(v)) for k, v in p.items()]
    css.append('  --canvas-veil: rgba(%s, 0.86);' % ', '.join(str(round(x * 255)) for x in p['base']))
    return '\n'.join(css + ['}'])

def vesktop(c):
    """The Vesktop theme "Wallpaper": vesktop.css (the look, on top of midnight) with the
    colours of both appearances as --wp-*; the light ones apply while macOS is light."""
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'vesktop.css'), encoding='utf-8') as f:
        template = f.read()
    block = lambda p, pad: [pad + '--wp-%s: %s;' % (k, hx(v)) for k, v in p.items()]
    css = ['/* ' + NOTE + ' */', ':root {'] + block(c['dark'], '    ') + ['}',
           '@media (prefers-color-scheme: light) {', '    :root {'] + block(c['light'], '        ') + ['    }', '}']
    return template.rstrip() + '\n' + '\n'.join(css)

# -- code editors -------------------------------------------------------------

def onedark(c):
    p, bg = c['dark'], c['dark']['base']
    one = dict(black=p['crust'], bg_d=p['mantle'], bg0=bg, bg1=p['surface0'], bg2=p['surface1'],
               bg3=p['surface2'], fg=p['subtext1'], grey=p['overlay1'], light_grey=p['overlay2'],
               red=p['red'], orange=p['peach'], yellow=p['yellow'], green=p['green'], cyan=p['teal'],
               blue=p['blue'], purple=p['mauve'], bg_blue=p['lavender'], bg_yellow=p['yellow'])
    def dark(x):
        h, _, s = colorsys.rgb_to_hls(*x)
        return hls_rgb(h, 0.36, s)
    one.update({'dark_' + k: dark(one[k]) for k in ('red', 'yellow', 'cyan', 'purple')})
    one.update(diff_add=over(one['green'], 0.16, bg), diff_delete=over(one['red'], 0.16, bg),
               diff_change=over(one['blue'], 0.16, bg), diff_text=over(one['blue'], 0.32, bg))
    return one

def nvim(c):
    """A palette for onedark.nvim, see nvim/lua/plugins/colorscheme.lua."""
    return '\n'.join(['-- ' + NOTE, 'return {'] + ['  %s = "%s",' % (k, hx(v)) for k, v in onedark(c).items()] + ['}'])

def zed(c):
    """The theme "Wallpaper", after One Dark Pro Glass: blurred, without hard borders."""
    t, accent = c['terminal'], hx(c['dark']['lavender'])
    o = {k: hx(v) for k, v in onedark(c).items()}
    clear = '#00000000'
    ui = {
        'background.appearance': 'blurred', 'background': o['black'] + 'dd',
        'surface.background': o['bg_d'], 'elevated_surface.background': o['bg0'],
        'status_bar.background': o['black'] + 'aa', 'title_bar.background': o['black'] + 'aa',
        'toolbar.background': clear, 'tab_bar.background': '#ffffff05', 'panel.background': '#ffffff08',
        'tab.inactive_background': clear, 'tab.active_background': '#ffffff0f',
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
        'editor.active_line.background': '#ffffff06', 'editor.line_number': o['grey'],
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
    one = onedark(c)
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
    return json.dumps({'$schema': 'https://zed.dev/schema/themes/v0.2.0.json', 'name': 'Wallpaper',
                       'author': NOTE, 'themes': [{'name': 'Wallpaper', 'appearance': 'dark', 'style': ui}]}, indent=2)

FILES = {'islet.json': islet, 'borders': borders, 'rex-wallpaper': rex,
         'rex-wallpaper-light': lambda c: rex(c, 'terminal_light'), 'btop.theme': btop,
         'obsidian.css': obsidian, 'zen.css': zen, 'nvim.lua': nvim, 'zed.json': zed,
         'vesktop.css': vesktop}

def main():
    image, out, mode = sys.argv[1:4]
    c = colours(image, mode)
    for name, write in FILES.items():
        with open(os.path.join(out, name + '.new'), 'w', encoding='utf-8') as f:
            f.write(write(c) + '\n')
        os.replace(f.name, os.path.join(out, name))     # whole, so no app reads half a file

if __name__ == '__main__':
    main()
