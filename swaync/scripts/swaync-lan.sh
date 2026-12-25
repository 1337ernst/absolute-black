#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         TOGGLE LAN        │
#                           │         SWITCH LAN         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Small script for the SwayNC LAN button: shows if the wired
# connection is on and turns it on/off.
# Script chico para el boton de LAN de SwayNC: muestra si la conexion por cable
# esta encendida y la enciende/apaga.

# @1337ernst  󰻞 : Needs: nmcli and notify-send.
# Necesita: nmcli y notify-send.

# @1337ernst  󰻞 : Usage / Uso:
# swaync-lan.sh status -> prints true or false / imprime true o false.
# swaync-lan.sh toggle -> turns LAN on or off  / enciende o apaga la LAN.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : CONN : Active ethernet profile, or the first ethernet profile
# if none is active.
# CONN : Perfil ethernet activo, o el primer perfil ethernet si no hay ninguno activo.
CONN="$(LC_ALL=C nmcli -t -f NAME,TYPE,DEVICE connection show --active | awk -F: '$2=="802-3-ethernet"{print $1; exit}')"
[ -z "$CONN" ] && CONN="$(LC_ALL=C nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-3-ethernet"{print $1; exit}')"

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │          AYUDANTES         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : is_on : Checks if the wired connection is active.
# is_on : Revisa si la conexion por cable esta activa.
is_on() {
  [ -n "$CONN" ] || return 1
  LC_ALL=C nmcli -t -f NAME connection show --active | grep -qx "$CONN"
}

case "$1" in
# @1337ernst  󰻞 : status : Prints true if on, false if off
# (SwayNC reads this to show the button state).
# status : Imprime true si esta encendida, false si esta apagada
# (SwayNC lo lee para el estado del boton).
  status)
    is_on && echo true || echo false
    ;;

# @1337ernst  󰻞 : toggle : Switches the wired connection. Also changes autoconnect
# so it stays off (or on) after a reboot.
# toggle : Cambia la conexion por cable. Tambien cambia el autoconnect para que
# se quede apagada (o encendida) despues de reiniciar.
  toggle)
    if [ -z "$CONN" ]; then
      notify-send "LAN" "No ethernet connection profile found"
      exit 1
    fi
    if is_on; then
      nmcli connection modify "$CONN" connection.autoconnect no
      nmcli connection down "$CONN"
    else
      nmcli connection modify "$CONN" connection.autoconnect yes
      nmcli connection up "$CONN"
    fi
    ;;
esac
