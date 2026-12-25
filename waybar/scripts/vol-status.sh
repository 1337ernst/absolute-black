#!/bin/bash

#                           ╭────────────────────────────╮
#                           │        VOLUME STATUS      │
#                           │      ESTADO DE VOLUMEN     │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Volume status for the waybar custom module. Always shows the
# headphones icon (active or muted) and the percentage, never the word "Muted".
# Estado del volumen para el modulo personalizado de waybar. Siempre muestra el
# icono de audifonos (activo o silenciado) y el porcentaje, nunca la palabra "Muted".

# @1337ernst  󰻞 : Needs: wpctl.
# Necesita: wpctl.

#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Gets the volume and turns it into a percentage.
# Obtiene el volumen y lo convierte en porcentaje.
vol="$(wpctl get-volume @DEFAULT_AUDIO_SINK@)"
pct="$(echo "$vol"|awk '{print int($2*100+0.5)}')"

is_muted=false
echo "$vol" | grep -q MUTED && is_muted=true

# @1337ernst  󰻞 : Treat 0% as muted too, so the icon gets the slash even if the
# volume was lowered to 0 instead of using mute.
# Trata el 0% como silenciado tambien, para que el icono lleve la raya aunque el
# volumen se haya bajado a 0 en vez de usar mute.
[ "$pct" -le 0 ] && is_muted=true

if $is_muted; then
  icon=" 󰟎"
else
  icon=" 󰋋"
  
fi

# @1337ernst  󰻞 : Prints the icon and the percentage for waybar.
# Imprime el icono y el porcentaje para waybar.
echo "<span font_size='118%' rise='200'>$icon</span><span rise='-0'> ${pct}</span>"

