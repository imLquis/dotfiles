#!/bin/bash
# Sparklines: 64 pt wide, one data point every 2 s. One script feeds both.
GRAPH=(
  graph.color=$GREY_4
  graph.fill_color=0x40${GREY_4:4}
  graph.line_width=1.0
  background.drawing=on
  background.color=$TRANSPARENT
  background.border_width=1
  background.border_color=$GREY_1
  background.corner_radius=0
  background.height=20
  icon.padding_left=6
  label.padding_right=6
)
sketchybar --add graph mem_graph right 64 \
           --set mem_graph "${GRAPH[@]}" icon=mem label="--%" \
           --add graph cpu_graph right 64 \
           --set cpu_graph "${GRAPH[@]}" icon=cpu label="--%" update_freq=2 \
                           script="$LAYOUT_DIR/plugins/graphs.sh"
