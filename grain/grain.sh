#!/bin/bash
# The grain overlay. Aliased to `grain` in ~/.zshrc.
#   grain 0.08          strength 0..1, size stays
#   grain 0.08 2        strength and grain size (device pixels, 1 = finest)
#   grain X 2           strength stays, only the size changes
#   grain               toggle on/off
#   grain on|off        force
# Values are remembered (see overlay.sh).
DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
NAME=grain CMD=grain OPT2=size DEF1=0.07 DEF2=1
HINT2="a whole number, 1..16"
valid2() { [[ $1 =~ ^([1-9]|1[0-6])$ ]]; }
. "$DIR/../overlay.sh"
