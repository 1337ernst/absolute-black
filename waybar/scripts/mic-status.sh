#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │         MIC STATUS        │
#                           │       ESTADO DEL MIC       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Microphone status for the waybar custom module. Shows if the
# microphone is on, muted or not connected.
# Estado del microfono para el modulo personalizado de waybar. Muestra si el microfono
# esta encendido, silenciado o desconectado.

# @1337ernst  󰻞 : Needs: wpctl.
# Necesita: wpctl.

#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Gets the volume info of the default microphone.
# Obtiene la info de volumen del microfono por defecto.
STATUS=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)

# @1337ernst  󰻞 : Picks the tooltip and the class depending on the microphone state.
# Elige el tooltip y la clase segun el estado del microfono.
if [ -z "$STATUS" ]; then
# @1337ernst  󰻞 : No info: the microphone is not connected.
# Sin info: el microfono no esta conectado.
    TOOLTIP="Microphone not connected"
    CLASS="disconnected"
elif echo "$STATUS" | grep -q "MUTED"; then
# @1337ernst  󰻞 : Muted.
# Silenciado.
    TOOLTIP="Microphone muted"
    CLASS="muted"
else
# @1337ernst  󰻞 : On.
# Encendido.
    TOOLTIP="Microphone on"
    CLASS="active"
fi

# @1337ernst  󰻞 : Prints the icon (empty text, the icon comes from the CSS), the
# tooltip and the class for waybar.
# Imprime el icono (texto vacio, el icono lo pone el CSS), el tooltip y la clase
# para waybar.
printf '{"text": " ", "tooltip": "%s", "class": "%s"}\n' "$TOOLTIP" "$CLASS"
