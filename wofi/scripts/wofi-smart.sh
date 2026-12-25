#!/bin/bash
# @1337ernst  󰻞 : Opens wofi with a different config depending on 
# which monitor is active.
# Abre wofi con una configuracion distinta segun el monitor activo.

#                               ╭──────────────────╮
#                               |    SETTINGS     |
#                               |     AJUSTES      |
#                               ╰──────────────────╯

# @1337ernst  󰻞 : "PRIMARY_MONITOR" is the monitor that uses the main wofi config. 
# Mine is DP-5. 
# On a laptop or single screen, replace it with your monitor name
# (run 'hyprctl monitors' to see the names).
# "PRIMARY_MONITOR" es el primer monitor que usa la configuracion principal de wofi,
# en mi caso DP-5
# Si usas una laptop o una sola pantalla, sustituyelo por el nombre de tu monitor
# (ejecuta 'hyprctl monitors' para ver los nombres).
PRIMARY_MONITOR="DP-5"

#                               ╭──────────────────╮
#                               │    DETECTION    │
#                               │    DETECCION     │
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Monitor of the currently focused workspace.
# Monitor del workspace actualmente enfocado.
ACTIVE_MONITOR=$(hyprctl activeworkspace -j | jq -r '.monitor')

#                               ╭──────────────────╮
#                               │      LAUNCH     │
#                               │    LANZAMIENTO   │
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Primary monitor -> main config / Secondary monitors -> 
# secondary config.
# Monitor principal -> config principal / Monitores secundarios -> config secundaria.
if [ "$ACTIVE_MONITOR" == "$PRIMARY_MONITOR" ]; then
    wofi --conf ~/.config/wofi/config --style ~/.config/wofi/style.css
else
    wofi --conf ~/.config/wofi/config-secondary --style ~/.config/wofi/style.css
fi
