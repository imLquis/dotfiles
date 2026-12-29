#!/bin/bash
# 24 cells, one per hour: ━━━━━━━━━━━━━━━━━━━━━━━──  95%
CELLS=24
H=$((10#$(date +%H))); M=$((10#$(date +%M)))
MIN=$(( H * 60 + M )); PCT=$(( MIN * 100 / 1440 ))
DONE=$(( MIN * CELLS / 1440 ))
a=""; b=""
for ((i = 0; i < CELLS; i++)); do if [ $i -lt $DONE ]; then a+="━"; else b+="━"; fi; done
sketchybar --set day_done label="$a" label.drawing=$([ -n "$a" ] && echo on || echo off) \
           --set day_left label="$b" label.drawing=$([ -n "$b" ] && echo on || echo off) \
           --set day_pct label="$PCT%"
