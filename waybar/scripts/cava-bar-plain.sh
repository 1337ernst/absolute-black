#!/bin/bash

#                           ╭────────────────────────────╮
#                           │       CAVA BAR PLAIN       │
#                           │       BARRAS DE CAVA       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Audio visualizer for the waybar custom module. Reads cava and prints
# the bars as text characters.
# Visualizador de audio para el modulo personalizado de waybar. Lee cava e imprime
# las barras como caracteres de texto.

# @1337ernst  󰻞 : Needs: cava.
# Necesita: cava.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : CONFIG : Cava config file for the waybar bars.
# CONFIG : Archivo de config de cava para las barras de waybar.
CONFIG="$HOME/dev/config/dotfiles/cava/waybar_cava_config"


#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Kills previous instances of this script and of cava to avoid
# duplicates.
# Mata las instancias anteriores de este script y de cava para evitar duplicados.
for pid in $(pgrep -f "cava-bar-plain.sh"); do
    if [ "$pid" != "$$" ]; then
        kill -9 "$pid" 2>/dev/null
    fi
done
pkill -9 -f "cava -p $CONFIG" 2>/dev/null

# @1337ernst  󰻞 : Loop: if cava stops, wait 2 seconds and start it again.
# Bucle: si cava se detiene, espera 2 segundos y lo inicia otra vez.
while true; do
    stdbuf -oL cava -p "$CONFIG" | awk -F';' '
    BEGIN {
        split("▁ ▂ ▃ ▄ ▅ ▆ ▇ █", bars, " ")
    }
    {
        out = ""
        for (i = 1; i <= NF; i++) {
            if ($i == "") continue
            out = out bars[$i + 1]
        }
        # Only emit when the frame actually changed
        if (out != last) {
            print out
            fflush()
            last = out
        }
    }
    '
    sleep 2
done
