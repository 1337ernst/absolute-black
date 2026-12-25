
#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         BUTTON ZEN        │
#                           │          ZEN BOTON         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Script for the SwayNC Zen button: turns Zen mode on, hides
# waybar and goes to the zen workspace. Press Esc to come back.
# Script para el boton Zen de SwayNC: enciende el modo Zen, esconde waybar y se va al
# workspace zen. Presiona Esc para volver.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : STATE_FILE : If this file exists, Zen mode is on.
# STATE_FILE : Si este archivo existe, el modo Zen esta encendido.
STATE_FILE="/tmp/.hypr_zen_active"

#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

if [ -f "$STATE_FILE" ]; then
# @1337ernst  󰻞 : Zen is on: leave the zen workspace, reset the submap and
# bring waybar back.
# Zen esta encendido: sale del workspace zen, resetea el submap y vuelve a
# abrir waybar.
  hyprctl dispatch togglespecialworkspace zen
    hyprctl dispatch 'hl.dsp.submap("reset")'
    waybar &
    disown
    rm -f "$STATE_FILE"
else
# @1337ernst  󰻞 : Zen is off: close waybar, go to zen workspace and
# enable the zen submap.
# Zen esta apagado: cierra waybar, se va al workspace zen y activa el submap zen.
    pkill -x waybar
    hyprctl dispatch togglespecialworkspace zen
    hyprctl dispatch 'hl.dsp.submap("zen")'
    touch "$STATE_FILE"
fi
