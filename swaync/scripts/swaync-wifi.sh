#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         TOGGLE WIFI       │
#                           │         SWITCH WIFI        │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Small script for the SwayNC Wifi button: shows if Wifi is on
# and turns it on/off.
# Script pequeño para el boton Wifi de SwayNC: muestra si el Wifi esta
# encendido y lo enciende/apaga.

# @1337ernst  󰻞 : Needs: nmcli and waybar.
# Necesita: nmcli y waybar.

# @1337ernst  󰻞 : Usage / Uso:
# swaync-wifi.sh status -> prints true or false / imprime true o false.
# swaync-wifi.sh toggle -> turns Wifi on or off / enciende o apaga el Wifi.

#                           ╭────────────────────────────╮
#                           │           HELPERS         │
#                           │          AYUDANTES         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : is_on : Checks if Wifi is on.
# is_on : Revisa si el Wifi esta encendido.
is_on() { [ "$(nmcli radio wifi)" = "enabled" ]; }

case "$1" in
# @1337ernst  󰻞 : status : Prints true if on, false if off
# (SwayNC reads this to show the button state).
# status : Imprime true si esta encendido, false si esta apagado
# (SwayNC lo lee para el estado del boton).
  status)
    is_on && echo true || echo false
    ;;
  
# @1337ernst  󰻞 : toggle : Switches Wifi and refreshes the waybar module.
# toggle : Cambia el Wifi y actualiza el modulo de waybar.
  toggle)
    if is_on; then
      nmcli radio wifi off
    else
      nmcli radio wifi on
    fi
    
# @1337ernst  󰻞 : Signal 8 tells waybar to update the Wifi module.
# La señal 8 le dice a waybar que actualice el modulo de Wifi.
    pkill -RTMIN+8 waybar
    ;;
esac
