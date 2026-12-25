#!/bin/bash

#                           ╭────────────────────────────╮
#                           │      TOGGLE BLUETOOTH     │
#                           │      SWITCH BLUETOOTH      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Small script for the SwayNC Bluetooth button: shows if Bluetooth
# is on and turns it on/off.
# Script pequeño para el boton de Bluetooth de SwayNC: muestra si el Bluetooth esta
# encendido y lo enciende/apaga.

# @1337ernst  󰻞 : Needs: bluetoothctl and waybar.
# Necesita: bluetoothctl y waybar.

# @1337ernst  󰻞 : Usage / Uso:
# swaync-bt.sh status -> prints true or false      / imprime true o false
# swaync-bt.sh toggle -> turns Bluetooth on or off / enciende o apaga el Bluetooth

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │          AYUDANTES         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : is_on : Checks if Bluetooth is powered on.
# is_on : Revisa si el Bluetooth esta encendido.
is_on() { bluetoothctl show | grep -q "Powered: yes"; }

case "$1" in
# @1337ernst  󰻞 : status : Prints true if on, false if off
# (SwayNC reads this to show the button state).
# status : Imprime true si esta encendido, false si esta apagado
# (SwayNC lo lee para el estado del boton).
  status)
    is_on && echo true || echo false
    ;;
  
# @1337ernst  󰻞 : toggle : Switches Bluetooth and refreshes the waybar module.
# toggle : Cambia el Bluetooth y actualiza el modulo de waybar.
  toggle)
    if is_on; then
      bluetoothctl power off
    else
      bluetoothctl power on
    fi
    
# @1337ernst  󰻞 : Signal 9 tells waybar to update the Bluetooth module.
# La señal 9 le dice a waybar que actualice el modulo de Bluetooth.
    pkill -RTMIN+9 waybar
    ;;
esac
