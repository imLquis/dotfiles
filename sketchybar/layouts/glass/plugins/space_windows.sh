#!/bin/bash

# Configuración: mostrar número solo en el workspace activo (true) o en ninguno excepto si está vacío (false)
SHOW_ACTIVE_WORKSPACE_NUMBER=true

# Determinar CONFIG_DIR si no está definido
if [ -z "$CONFIG_DIR" ]; then
  CONFIG_DIR="$HOME/.config/sketchybar"
fi

source "$CONFIG_DIR/colors.sh"
source "$CONFIG_DIR/plugins/icon_map_fn.sh"

# Obtener el workspace enfocado
FOCUSED="$FOCUSED_WORKSPACE"
if [ -z "$FOCUSED" ]; then
  FOCUSED=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --focused 2>/dev/null)
fi

# Obtener todos los workspaces disponibles
ALL_WORKSPACES=$($HOME/.config/sketchybar/plugins/wm.sh list-workspaces --all 2>/dev/null)
if [ -z "$ALL_WORKSPACES" ]; then
  ALL_WORKSPACES="1 2 3 4 5 6 7 8 9"
fi

# Inicializar contadores e iconos para cada workspace
for sid in $ALL_WORKSPACES; do
  clean_sid=$(echo "$sid" | tr -c 'a-zA-Z0-9_' '_')
  eval "space_icons_${clean_sid}=''"
  eval "space_count_${clean_sid}=0"
done

# Obtener todas las ventanas activas en una sola llamada y agruparlas por workspace
while IFS=$'\t' read -r ws app; do
  [ -z "$ws" ] && continue
  clean_ws=$(echo "$ws" | tr -c 'a-zA-Z0-9_' '_')
  icon_map "$app"
  eval "space_icons_${clean_ws}+=\" \$icon_result\""
  eval "space_count_${clean_ws}=\$(( space_count_${clean_ws} + 1 ))"
done < <($HOME/.config/sketchybar/plugins/wm.sh list-windows --all --format "%{workspace}%{tab}%{app-name}" 2>/dev/null)

# Construir los comandos para actualizar todos los espacios en una sola invocación
sketchybar_args=()
for sid in $ALL_WORKSPACES; do
  clean_sid=$(echo "$sid" | tr -c 'a-zA-Z0-9_' '_')
  eval "icons=\"\${space_icons_${clean_sid}}\""
  eval "count=\"\${space_count_${clean_sid}:-0}\""
  icons="${icons# }"

  is_focused=0
  if [ "$sid" = "$FOCUSED" ]; then
    is_focused=1
  fi

  # Mostrar el espacio si tiene ventanas abiertas O si es el espacio actualmente enfocado
  if [ "$count" -gt 0 ] || [ "$is_focused" -eq 1 ]; then
    drawing="on"
  else
    drawing="off"
  fi

  # Resaltado y visualización de número
  if [ "$is_focused" -eq 1 ]; then
    bg_color="$ACCENT_COLOR"
    text_color="$WHITE"

    if [ -n "$icons" ]; then
      if [ "$SHOW_ACTIVE_WORKSPACE_NUMBER" = true ]; then
        icon_val="$sid"
        icon_draw="on"
        icon_p_right=3
        label_p_left=3
      else
        icon_val=""
        icon_draw="off"
        icon_p_right=0
        label_p_left=8
      fi
      label_draw="on"
    else
      # Workspace activo pero sin aplicaciones abiertas: mostrar número
      icon_val="$sid"
      icon_draw="on"
      icon_p_right=8
      label_p_left=0
      label_draw="off"
    fi
  else
    # Inactivos: no muestran número, solo los iconos de aplicaciones abiertas
    bg_color="$ITEM_BG_COLOR"
    text_color="$WHITE"
    icon_val=""
    icon_draw="off"
    icon_p_right=0
    label_p_left=8
    label_draw="on"
  fi

  sketchybar_args+=(
    --set "space.$sid"
    drawing="$drawing"
    icon="$icon_val"
    icon.drawing="$icon_draw"
    icon.color="$text_color"
    icon.font="SF Pro:Semibold:12.5"
    icon.padding_left=8
    icon.padding_right="$icon_p_right"
    label="$icons"
    label.drawing="$label_draw"
    label.color="$text_color"
    label.padding_left="$label_p_left"
    label.padding_right=8
    background.color="$bg_color"
    background.drawing="on"
  )
done

if [ ${#sketchybar_args[@]} -gt 0 ]; then
  sketchybar "${sketchybar_args[@]}"
fi
