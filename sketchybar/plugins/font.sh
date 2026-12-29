#!/bin/bash
# Font override for every layout: swaps the font family of all text labels while
# keeping each label's weight and size. Icons keep their fonts, because SF
# Symbols, app icons and Nerd Font glyphs only exist in the font they come from.
# The choice is set with `theme.sh font` and stored in ~/.cache/sketchybar_font;
# "layout" (or no file) keeps each layout's own fonts.
#   font_families     all installed font families
#   font_cycle        the installed ones of FONT_CYCLE, for `theme.sh font next`
#   font_apply        apply the stored font to the loaded bar (sketchybarrc)

FONT_FILE="$HOME/.cache/sketchybar_font"

# `theme.sh font next` cycles through these, skipping any that aren't installed
FONT_CYCLE=(
  "SF Pro Rounded"
  "New York"
  "Avenir Next"
  "Helvetica Neue"
  "Menlo"
  "DepartureMono Nerd Font"
  "JetBrainsMono Nerd Font"
  "GeistMono Nerd Font"
  "Iosevka Nerd Font"
  "Maple Mono"
)

# Label fonts never swapped: these hold icons, not text
FONT_KEEP="sketchybar-app-font"

font_families() {
  osascript -l JavaScript -e 'ObjC.import("AppKit");
    $.NSFontManager.sharedFontManager.availableFontFamilies.js.map(x => x.js).join("\n")'
}

font_cycle() {
  local all f
  all="$(font_families)"
  for f in "${FONT_CYCLE[@]}"; do grep -qxF "$f" <<<"$all" && echo "$f"; done
}

# font_styles <family> <style>...: for each style name (e.g. "Semibold"), prints
# "<style><TAB><the family's closest upright style>". Nothing if not installed.
font_styles() {
  osascript -l JavaScript - "$@" <<'EOF'
ObjC.import("AppKit");
function run(argv) {
  const members = $.NSFontManager.sharedFontManager.availableMembersOfFontFamily(argv[0]);
  if (!members || members.isNil()) return "";
  // [style, weight] of the upright, normal-width faces (no italic / condensed / expanded)
  const faces = members.js.map(m => m.js.map(v => ObjC.unwrap(v)))
    .filter(m => (m[3] & (1 | 32 | 64)) === 0).map(m => [m[1], m[2]]);
  if (!faces.length) return "";
  const weight = { ultralight: 2, thin: 3, light: 3, regular: 5, book: 5, medium: 6,
                   semibold: 8, demibold: 8, bold: 9, heavy: 10, extrabold: 10, black: 11 };
  return argv.slice(1).map(style => {
    const exact = faces.find(f => f[0].toLowerCase() === style.toLowerCase());
    if (exact) return style + "\t" + exact[0];
    const w = weight[style.toLowerCase().replace(/[^a-z]/g, "")] ?? 5;
    const best = faces.reduce((a, b) => Math.abs(b[1] - w) < Math.abs(a[1] - w) ? b : a);
    return style + "\t" + best[0];
  }).join("\n");
}
EOF
}

font_apply() {
  local family items item font fam style size args=() styles=() lines=() line map
  family="$(cat "$FONT_FILE" 2>/dev/null)"
  [ -z "$family" ] || [ "$family" = layout ] && return 0

  # Every item's label font, as "item<TAB>Family:Style:Size"
  items="$(sketchybar --query bar | jq -r '.items[]')"
  while IFS= read -r item; do
    font="$(sketchybar --query "$item" | jq -r '.label.font // empty')"
    [ -n "$font" ] || continue
    fam="${font%%:*}"
    [ "$fam" = "$FONT_KEEP" ] || [ "$fam" = "$family" ] && continue
    lines+=("$item"$'\t'"$font")
    style="${font#*:}"; style="${style%:*}"
    case " ${styles[*]} " in *" $style "*) ;; *) styles+=("$style") ;; esac
  done <<<"$items"
  [ ${#lines[@]} -gt 0 ] || return 0

  map="$(font_styles "$family" "${styles[@]}")"
  [ -n "$map" ] || { echo "font: $family is not installed, keeping the layout's fonts" >&2; return 1; }

  for line in "${lines[@]}"; do
    item="${line%%$'\t'*}"; font="${line#*$'\t'}"
    style="${font#*:}"; style="${style%:*}"
    size="${font##*:}"
    style="$(awk -F'\t' -v s="$style" '$1 == s { print $2; exit }' <<<"$map")"
    args+=(--set "$item" label.font="$family:${style:-Regular}:$size")
  done
  sketchybar "${args[@]}"
}
