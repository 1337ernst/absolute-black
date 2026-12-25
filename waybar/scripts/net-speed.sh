#!/bin/bash

#                           ╭────────────────────────────╮
#                           │       NETWORK STATUS      │
#                           │        ESTADO DE RED       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Network status for the waybar custom module. Shows an icon
# depending on the connection type (LAN, Wifi or none). Updates every 2 seconds.
# Estado de red para el modulo personalizado de waybar. Muestra un icono segun el
# tipo de conexion (LAN, Wifi o ninguna). Se actualiza cada 2 segundos.


#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

while true; do
# @1337ernst  󰻞 : Gets the interface used by the default route.
# Obtiene la interfaz que usa la ruta por defecto.
    IFACE=$(ip route show default | awk '/default/ {print $5; exit}')

# @1337ernst  󰻞 : No Wifi or LAN: show the Nerd Font disconnected icon and check again.
# Ni Wifi ni LAN: muestra el icono de desconectado de Nerd Font y revisa otra vez.
    if [ -z "$IFACE" ]; then
        echo '{"text": "󰇨", "class": "disconnected"}'
        sleep 2
        continue
    fi

    case "$IFACE" in
        enp*|eth*)
# @1337ernst  󰻞 : LAN: empty text, the icon comes from the CSS (SVG).
# LAN: texto vacio, el icono lo pone el CSS (SVG).
            echo '{"text": " ", "class": "lan"}'
            ;;
        wlp*|wlan*)
# @1337ernst  󰻞 : Wifi: Nerd Font icon.
# Wifi: icono de Nerd Font.
            echo '{"text": "󰖩", "class": "wifi"}'
            ;;
        *)
# @1337ernst  󰻞 : Other interface: Nerd Font icon.
# Otra interfaz: icono de Nerd Font.
            echo '{"text": "", "class": "unknown"}'
            ;;
    esac

    sleep 2
done
