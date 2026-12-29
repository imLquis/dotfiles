#!/bin/bash

# Registrar el evento personalizado para cambios de workspace en AeroSpace
sketchybar --add event aerospace_workspace_change 2>/dev/null

# Eliminar todos los espacios existentes para evitar duplicados
sketchybar --remove '/space\..*/'
sketchybar --remove space_separator 2>/dev/null

# Obtener todos los workspaces disponibles en AeroSpace
WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
if [ -z "$WORKSPACES" ]; then
  WORKSPACES="1 2 3 4 5 6 7 8 9"
fi

# Añadir cada espacio a SketchyBar
for sid in $WORKSPACES; do
  sketchybar --add item space."$sid" left \
             --set space."$sid" \
               label.font="sketchybar-app-font:Regular:13.0" \
               label.padding_right=8 \
               label.padding_left=8 \
               label.y_offset=-1 \
               icon.font="$FONT:Regular:11.0" \
               icon.padding_left=8 \
               icon.padding_right=4 \
               icon.y_offset=0 \
               padding_left=2 \
               padding_right=2 \
               background.drawing=on \
               background.height=20 \
               drawing=off \
               click_script="$HOME/.config/sketchybar/plugins/wm.sh workspace $sid"
done

# Añadir separador de espacios y suscribirlo a eventos de ventanas y workspaces
# Invisible helper item: it only runs the script that redraws the spaces.
sketchybar --add item space_separator left \
           --set space_separator icon.drawing=off \
                                 padding_left=0 \
                                 padding_right=0 \
                                 label.drawing=off \
                                 background.drawing=off \
                                 script="$LAYOUT_DIR/plugins/space_windows.sh" \
           --subscribe space_separator space_windows_change front_app_switched aerospace_workspace_change

# Inicializar todos los espacios de inmediato
"$LAYOUT_DIR/plugins/space_windows.sh"
