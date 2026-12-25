#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         LAN MENU          │
#                           │        MENU DE LAN         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Wofi menu to manage the wired connection: connect/disconnect, see
# status, renew the IP, copy the IP and manage profiles.
# Menu de wofi para manejar la conexion por cable: conectar/desconectar, ver el estado,
# renovar la IP, copiar la IP y manejar perfiles.

# @1337ernst  󰻞 : Needs : nmcli, wofi, swaync-client, notify-send and wl-copy.
# Necesita: nmcli, wofi, swaync-client, notify-send y wl-copy.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

BACK="󱞳 Back"
EXIT="󰗼 Exit"

# @1337ernst  󰻞 : WOFI_FLAGS : Flags for every menu with your wofi config and style.
# WOFI_INPUT_FLAGS : Same, but with the search bar so you can type.
# WOFI_FLAGS : Opciones para todos los menus con tu config y estilo de wofi.
# WOFI_INPUT_FLAGS : Igual, pero con la barra de busqueda para poder escribir.
WOFI_FLAGS="--conf $HOME/.config/wofi/config-dmenu --style $HOME/.config/wofi/style-dmenu.css --dmenu --sort-order=default --cache-file=/dev/null --hide-search"
WOFI_INPUT_FLAGS="--conf $HOME/.config/wofi/config-dmenu --style $HOME/.config/wofi/style-dmenu.css --dmenu --sort-order=default --cache-file=/dev/null"


#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │         AYUDANTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : open_swaync : Opens the SwayNC panel (used by the Back option).
# open_swaync : Abre el panel de SwayNC (lo usa la opcion Back).
open_swaync() {
    swaync-client -t -sw
}

# @1337ernst  󰻞 : get_eth_iface : Gets the name of the ethernet interface.
# get_eth_iface : Obtiene el nombre de la interfaz ethernet.
get_eth_iface() {
    nmcli -t -f DEVICE,TYPE device status | awk -F: '$2=="ethernet"{print $1; exit}'
}

# @1337ernst  󰻞 : get_active_conn : Gets the name of the active connection on an interface.
# get_active_conn : Obtiene el nombre de la conexion activa en una interfaz.
get_active_conn() {
    local iface="$1"
    nmcli -g GENERAL.CONNECTION device show "$iface" 2>/dev/null
}

#                           ╭────────────────────────────╮
#                           │          ACTIONS          │
#                           │          ACCIONES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : view_status : Shows interface, state, IP, gateway, DNS, MAC and speed.
# view_status : Muestra interfaz, estado, IP, gateway, DNS, MAC y velocidad.
view_status() {
    local iface="$1"
    local ip gw dns mac speed duplex state

    ip=$(nmcli -g IP4.ADDRESS device show "$iface" | head -1)
    gw=$(nmcli -g IP4.GATEWAY device show "$iface")
    dns=$(nmcli -g IP4.DNS device show "$iface" | tr '|' ',' )
    mac=$(nmcli -g GENERAL.HWADDR device show "$iface")
    speed=$(cat "/sys/class/net/$iface/speed" 2>/dev/null)
    duplex=$(cat "/sys/class/net/$iface/duplex" 2>/dev/null)
    state=$(nmcli -g GENERAL.STATE device show "$iface")

    local info="Interface: $iface
State: ${state:-N/A}
IP: ${ip:-N/A}
Gateway: ${gw:-N/A}
DNS: ${dns:-N/A}
MAC: ${mac:-N/A}
Speed: ${speed:-?} Mb/s (${duplex:-?})
$BACK
$EXIT"

local choice
    choice=$(echo -e "$info" | wofi $WOFI_FLAGS --prompt "LAN Status")
      [ "$choice" = "$EXIT" ] && exit 0
            main_menu
    }
# @1337ernst  󰻞 : toggle_connection : Disconnects if connected, connects if not.
# toggle_connection : Desconecta si esta conectado, conecta si no.
toggle_connection() {
    local iface="$1" state="$2"
    if [ "$state" = "connected" ]; then
        nmcli device disconnect "$iface" > /dev/null 2>&1
    else
        nmcli device connect "$iface" > /dev/null 2>&1
    fi
    main_menu
}

# @1337ernst  󰻞 : renew_dhcp : Renews the IP by putting the active connection
# down and up.
# renew_dhcp : Renueva la IP bajando y subiendo la conexion activa.
renew_dhcp() {
    local iface="$1"
    local conn
    conn=$(get_active_conn "$iface")
    if [ -z "$conn" ] || [ "$conn" = "--" ]; then
        notify-send "LAN" "No active connection on $iface" -u critical
        main_menu
        return
    fi
    nmcli connection down "$conn" > /dev/null 2>&1
    nmcli connection up "$conn" > /dev/null 2>&1
    notify-send "LAN" "IP renewed on $iface"
    main_menu
}

# @1337ernst  󰻞 : restart_connection : Disconnects and connects the interface again.
# restart_connection : Desconecta y vuelve a conectar la interfaz.
restart_connection() {
    local iface="$1"
    nmcli device disconnect "$iface" > /dev/null 2>&1
    sleep 1
    nmcli device connect "$iface" > /dev/null 2>&1
    notify-send "LAN" "Connection $iface restarted"
    main_menu
}

# @1337ernst  󰻞 : copy_ip : Copies the current IP to the clipboard.
# copy_ip : Copia la IP actual al portapapeles.
copy_ip() {
    local iface="$1"
    local ip
    ip=$(nmcli -g IP4.ADDRESS device show "$iface" | head -1 | cut -d/ -f1)
    if [ -n "$ip" ]; then
        echo -n "$ip" | wl-copy
        notify-send "LAN" "IP copied: $ip"
    else
        notify-send "LAN" "No IP assigned" -u critical
    fi
    main_menu
}

# @1337ernst  󰻞 : new_dhcp_connection : Creates a new connection with
# automatic IP (DHCP). Asks for the name only.
# new_dhcp_connection : Crea una conexion nueva con IP automatica (DHCP).
# Solo pide el nombre.
new_dhcp_connection() {
    local iface="$1"
    local name
    name=$(wofi $WOFI_INPUT_FLAGS --prompt "Connection name")
    [ -z "$name" ] && { main_menu; return; }

    nmcli connection add type ethernet con-name "$name" ifname "$iface" ipv4.method auto > /dev/null 2>&1
    nmcli connection up "$name" > /dev/null 2>&1
    notify-send "LAN" "Connection '$name' created (DHCP)"
    main_menu
}

# @1337ernst  󰻞 : new_static_connection : Creates a new connection with a fixed IP.
# Asks for name, IP, gateway and DNS.
# new_static_connection : Crea una nueva conexion con IP fija.
# Pide nombre, IP, gateway y DNS.
new_static_connection() {
    local iface="$1"
    local name ip gw dns

    name=$(wofi $WOFI_INPUT_FLAGS --prompt "Connection name")
    [ -z "$name" ] && { main_menu; return; }

    ip=$(wofi $WOFI_INPUT_FLAGS --prompt "IP/CIDR (e.g. 192.168.1.50/24)")
    [ -z "$ip" ] && { main_menu; return; }

    gw=$(wofi $WOFI_INPUT_FLAGS --prompt "Gateway (e.g. 192.168.1.1)")
    dns=$(wofi $WOFI_INPUT_FLAGS --prompt "DNS (e.g. 1.1.1.1,8.8.8.8)")

    nmcli connection add type ethernet con-name "$name" ifname "$iface" \
        ipv4.method manual ipv4.addresses "$ip" \
        ipv4.gateway "$gw" ipv4.dns "$dns" > /dev/null 2>&1
    nmcli connection up "$name" > /dev/null 2>&1
    notify-send "LAN" "Static connection '$name' created"
    main_menu
}

#                           ╭────────────────────────────╮
#                           │           MENUS           │
#                           │           MENUS            │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : profile_menu : Lists wired profiles. Pick one to activate or forget it,
# or create a new connection (DHCP or static IP).
# profile_menu : Lista los perfiles por cable. Elige uno para activarlo u olvidarlo,
# o crea una conexion nueva (DHCP o IP fija).
profile_menu() {
    local iface="$1"
    local -a names
    local i=0
    while IFS= read -r name; do
        [ -z "$name" ] && continue
        names[i]="$name"
        i=$((i+1))
    done < <(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-3-ethernet"{print $1}')

    local menu=""
    for n in "${names[@]}"; do
        if [ -z "$menu" ]; then menu="$n"; else menu+="\n$n"; fi
    done
    if [ -n "$menu" ]; then
        menu+="\n󰐕 New connection (DHCP)\n󰐕 New connection (Static IP)\n$BACK\n$EXIT"
    else
        menu="󰐕 New connection (DHCP)\n󰐕 New connection (Static IP)\n$BACK\n$EXIT"
    fi

    local choice
    choice=$(echo -e "$menu" | wofi $WOFI_FLAGS --prompt "Wired Profiles")

    case "$choice" in
        "$EXIT")
            exit 0
            ;;
          "$BACK"|"")
            main_menu
            return
            ;;
        "󰐕 New connection (DHCP)") new_dhcp_connection "$iface" ;;
        "󰐕 New connection (Static IP)") new_static_connection "$iface" ;;
        *)
            local action
            action=$(echo -e "󰖩 Activate\n󰆴 Forget\n$BACK\n$EXIT" | wofi $WOFI_FLAGS --prompt "$choice")
            case "$action" in
                "󰖩 Activate")
                    nmcli connection up "$choice" > /dev/null 2>&1
                    notify-send "LAN" "Profile '$choice' activated"
                    ;;
                "󰆴 Forget")
                    nmcli connection delete "$choice" > /dev/null 2>&1
                    notify-send "LAN" "Profile '$choice' deleted"
                    ;;
                "$BACK")
                    profile_menu "$iface"
                    return
                    ;;
                "$EXIT")
                    exit 0
                    ;;
                "")
                    profile_menu "$iface"
                    return
                    ;;
                esac
                    main_menu
                    ;;
                esac
            }

#                           ╭────────────────────────────╮
#                           │         MAIN MENU         │
#                           │       MENU PRINCIPAL       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : main_menu : Main menu. Shows the connection state and the options to
# connect/disconnect, see status, renew the IP, restart, copy the IP and manage profiles.
# main_menu : Menu principal. Muestra el estado de la conexion y las opciones para
# conectar/desconectar, ver el estado, renovar la IP, reiniciar, copiar la IP y
# manejar perfiles.
main_menu() {
    local iface state toggle_label
    iface=$(get_eth_iface)

    if [ -z "$iface" ]; then
        notify-send "LAN" "No ethernet interface detected" -u critical
        exit 1
    fi

    state=$(nmcli -t -f DEVICE,STATE device status | awk -F: -v i="$iface" '$1==i{print $2}')

    if [ "$state" = "connected" ]; then
        toggle_label="󰈀 Disconnect ($iface)"
    else
        toggle_label="󰈁 Connect ($iface)"
    fi

    local menu="$toggle_label\n󰋼 View status\n󰑐 Renew IP\n󰜉 Restart connection\n󰆏 Copy IP\n󰈁 Profiles / New connection\n$BACK\n$EXIT"

    local choice
    choice=$(echo -e "$menu" | wofi $WOFI_FLAGS --prompt "LAN ($state)")

    case "$choice" in
        "$toggle_label") toggle_connection "$iface" "$state" ;;
        "󰋼 View status") view_status "$iface" ;;
        "󰑐 Renew IP") renew_dhcp "$iface" ;;
        "󰜉 Restart connection") restart_connection "$iface" ;;
        "󰆏 Copy IP") copy_ip "$iface" ;;
        "󰈁 Profiles / New connection") profile_menu "$iface" ;;
        "$BACK") open_swaync ;;
        "$EXIT"|"") exit 0 ;;
        *) exit 0 ;;
    esac
}

main_menu

