#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │       ESCAPE HANDLER      │
#                           │      MANEJO DE ESCAPE      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Script for the Escape key: closes pavucontrol if it is the
# focused window, does nothing otherwise.
# Script para la tecla Escape: cierra pavucontrol si es la ventana en foco, si no
# hace nada.

# @1337ernst  󰻞 : Needs: hyprctl and jq.
# Necesita: hyprctl y jq.


#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Gets the class of the focused window.
# Obtiene la clase de la ventana en foco.
class=$(hyprctl activewindow -j | jq -r '.class')

# @1337ernst  󰻞 : It is pavucontrol: close it.
# Es pavucontrol: lo cierra.
if [ "$class" = "org.pulseaudio.pavucontrol" ]; then
    hyprctl dispatch 'hl.dsp.window.close()'
fi
