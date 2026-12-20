#!/bin/bash

# dots <percent> [cells] -> braille dot meter, e.g. 60 -> ⣿⣿⣿⣀⣀
# Braille cells look like the wallpaper's dot-matrix shading.
dots() {
  local pct=${1:-0} cells=${2:-5} out="" i filled
  filled=$(( (pct * cells + 50) / 100 ))
  [ "$pct" -gt 0 ] && [ "$filled" -eq 0 ] && filled=1
  for ((i = 0; i < cells; i++)); do
    if [ "$i" -lt "$filled" ]; then out+="⣿"; else out+="⣀"; fi
  done
  echo "$out"
}
