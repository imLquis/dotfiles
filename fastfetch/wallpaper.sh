#!/bin/sh
# Name of the wallpaper and, if Elegante recoloured it, the theme: "a painting of a mountain · nord"
# wallpaper/sync.sh writes down which picture it is.
f="$(sed -n 's/^pic:\(.*\)|[a-z]*$/\1/p' ~/.cache/wallpaper/stamp 2>/dev/null)"
[ -n "$f" ] || exit 1
about="${f%.*}.json"
if [ -f "$about" ]; then
  theme="$(jq -r '.theme // empty' "$about")"
  source="$(jq -r '.source // empty' "$about")"
  [ -n "$source" ] && f=$source
fi
name="$(basename "${f%.*}" | tr '_-' '  ' | cut -c1-24)"
echo "$name${theme:+ · $theme}"
