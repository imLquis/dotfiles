#!/bin/bash
# The wallpaper veil (fake window transparency). Aliased to `transparency` in ~/.zshrc.
#   transparency 0.1        strength 0..1, blur stays
#   transparency 0.1 4      strength and wallpaper blur (points, 0 = sharp)
#   transparency X 4        strength stays, only the blur changes
#   transparency            toggle on/off
#   transparency on|off     force
# Values are remembered (see overlay.sh).
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
NAME=veil CMD=transparency OPT2=blur DEF1=0.06 DEF2=8
HINT2="0..100"
valid2() { number "$1" && awk "BEGIN { exit !($1 <= 100) }"; }
. "$DIR/../overlay.sh"
