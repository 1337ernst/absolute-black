#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         WIFI MENU         │
#                           │        MENU DE WIFI        │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Wofi menu to manage Wifi: turn it on/off, scan, connect, see
# network info, copy passwords and forget networks.
# Menu de wofi para manejar el Wifi: encender/apagar, buscar, conectar, ver info
# de la red, copiar contraseñas y olvidar redes.

# @1337ernst  󰻞 : Needs: nmcli, wofi, swaync-client, notify-send and wl-copy.
# Necesita: nmcli, wofi, swaync-client, notify-send y wl-copy.

#                           ╭────────────────────────────╮
#                           │         SETTINGS          │
#                           │          AJUSTES           │
#                           ╰────────────────────────────╯

TOGGLE_ON="󰖩 Turn on Wifi"
TOGGLE_OFF="󰖪 Turn off Wifi"
RESCAN="󰑐 Scan for networks"
MANAGE="󰀻 Manage saved networks"
BACK="󱞳 Back"
EXIT="󰗼 Exit"
SHOW_PASS="󰈈 Show while typing"
HIDE_PASS="󰈉 Hide while typing"

# @1337ernst  󰻞 : WOFI : Commands that open every menu with your wofi config and style.
# The password ones use their own config and style.
# WOFI : Comandos que abren todos los menus con tu config y estilo de wofi.
# Los de contraseña usan su propia config y estilo.
WOFI="wofi --conf $HOME/.config/wofi/config-dmenu --style $HOME/.config/wofi/style-dmenu.css --dmenu --sort-order=default --cache-file=/dev/null --hide-search"
WOFI_PASS_HIDDEN="wofi --conf $HOME/.config/wofi/config-password --style $HOME/.config/wofi/style-password.css --dmenu --password --cache-file=/dev/null --filter-rate=600000"
WOFI_PASS_SHOWN="wofi --conf $HOME/.config/wofi/config-password --style $HOME/.config/wofi/style-password.css --dmenu --cache-file=/dev/null--filter-rate=600000"

# @1337ernst  󰻞 : pass : Filled by ask_password when it succeeds.
# connect_network reads it.
# pass : Lo llena ask_password cuando sale bien. connect_network lo lee. 
pass=""

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │         AYUDANTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : open_swaync : Opens the SwayNC panel (used by the Back option).
# open_swaync : Abre el panel de SwayNC (lo usa la opcion Back).
open_swaync() {
    swaync-client -t -sw
}

# @1337ernst  󰻞 : get_iface : Gets the name of the Wifi interface. 
# get_iface : Obtiene el nombre de la interfaz Wifi.
get_iface() {
    nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="wifi"{print $1; exit}'
}

# @1337ernst  󰻞 : signal_icon : Picks an icon based on the signal strength.
# signal_icon : Elige un icono segun la fuerza de la señal.
signal_icon() {
    local sig="$1"
    if [ "$sig" -ge 80 ]; then echo "󰤨"
    elif [ "$sig" -ge 55 ]; then echo "󰤥"
    elif [ "$sig" -ge 30 ]; then echo "󰤢"
    else echo "󰤟"
    fi
}

# @1337ernst  󰻞 : is_saved : Checks if the network is already saved.
# is_saved : Revisa si la red ya esta guardada.
is_saved() {
    nmcli -t -f NAME,TYPE connection show | awk -F: -v s="$1" '$2=="802-11-wireless" && $1==s{found=1} END{exit !found}'
}

# @1337ernst  󰻞 : mac_mode_of : Gets the MAC mode of a saved network
# (permanent by default).
# mac_mode_of : Obtiene el modo de MAC de una red guardada (permanent por defecto).
mac_mode_of() {
    local ssid="$1" mode
    mode=$(nmcli -g 802-11-wireless.cloned-mac-address connection show "$ssid" 2>/dev/null)
    [ -z "$mode" ] && mode="permanent"
    echo "$mode"
}

#                           ╭────────────────────────────╮
#                           │          ACTIONS          │
#                           │          ACCIONES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : confirm_open_network : Asks for confirmation before joining a network
# without a password.
# confirm_open_network : Pide confirmacion antes de entrar a una red sin contraseña.
confirm_open_network() {
    local ssid="$1"
    local choice
    choice=$(echo -e "󰀦 Yes, connect anyway\n$BACK" | $WOFI --prompt "Open network: $ssid")
    if [ "$choice" = "$BACK" ]; then
        open_swaync
        return 1
    fi
    [ "$choice" = "󰀦 Yes, connect anyway" ]
}

# @1337ernst  󰻞 : ask_password : Password window with a Show/Hide row, Back and Exit.
# It remembers your Show/Hide choice between retries. Sets $pass.
# Returns 0 = ok, 1 = Exit, 2 = Back/Esc.
# ask_password : Ventana de contraseña con una fila Show/Hide, Back y Exit.
# Recuerda tu eleccion de Show/Hide entre intentos. Llena $pass.
# Devuelve 0 = ok, 1 = Exit, 2 = Back/Esc.
PASS_VISIBLE=0
ask_password() {
    local ssid="$1" error_msg="$2"
    while true; do
        local icon base toggle prompt out rc
        if [ "$PASS_VISIBLE" = 1 ]; then
            icon=$'\U000f0209'; base="$WOFI_PASS_SHOWN"
            toggle="$icon  Hide"
        else
            icon=$'\U000f0208'; base="$WOFI_PASS_HIDDEN"
            toggle="$icon  Show"
        fi
        prompt="$icon  Password: $ssid"
        [ -n "$error_msg" ] && prompt="$error_msg  |  $prompt"

        out=$(printf '%s\n%s\n%s\n' "$toggle" "$BACK" "$EXIT" | $base --prompt "$prompt")
        rc=$?
        [ "$rc" -ne 0 ] && return 2

        case "$out" in
            "$toggle") PASS_VISIBLE=$(( 1 - PASS_VISIBLE )) ;;
            "$BACK"|"") return 2 ;;
            "$EXIT") return 1 ;;
            *) pass="$out"; return 0 ;;
        esac
    done
}

# @1337ernst  󰻞 : connect_network : Connects to a network. Saved ones connect directly,
# open ones ask for confirmation, the rest ask for the password.
# If the password is wrong, the error shows in the same window and asks again.
# connect_network : Conecta a una red. Las guardadas conectan directo, las abiertas
# piden confirmacion, las demas piden contraseña.
# Si la contraseña esta mal, el error sale en la misma ventana y vuelve a preguntar.
connect_network() {
    local ssid="$1" security="$2"

    if is_saved "$ssid"; then
        nmcli connection up "$ssid" > /tmp/wifi-menu.log 2>&1
        if [ $? -eq 0 ]; then
            notify-send "Wifi" "Connected to $ssid"
        else
            notify-send "Wifi" "Failed to connect to $ssid" -u critical
        fi
        return
    fi

    if [ "$security" = "--" ]; then
        confirm_open_network "$ssid" || return
        nmcli device wifi connect "$ssid" > /tmp/wifi-menu.log 2>&1
        if [ $? -eq 0 ]; then
            notify-send "Wifi" "Connected to $ssid"
        else
            notify-send "Wifi" "Failed to connect to $ssid" -u critical
        fi
        return
    fi

    # Loop here instead of bailing out on a wrong password: the error
    # is shown inline in the next ask_password prompt, in the SAME
    # window flow, instead of a separate system notification.
    local error_msg=""
    while true; do
        ask_password "$ssid" "$error_msg"
        local rc=$?
        if [ "$rc" -eq 2 ]; then
            main_menu
            return
        elif [ "$rc" -ne 0 ]; then
            return
        fi

        nmcli device wifi connect "$ssid" password "$pass" > /tmp/wifi-menu.log 2>&1
        if [ $? -eq 0 ]; then
            notify-send "Wifi" "Connected to $ssid"
            return
        else
            error_msg="󰀦 Wrong password, try again"
        fi
    done
}

# @1337ernst  󰻞 : show_network_info : Shows IP, gateway, DNS, security and MAC mode.
# show_network_info : Muestra IP, gateway, DNS, seguridad y modo de MAC.
show_network_info() {
    local ssid="$1" security="$2"
    local iface ip gw dns mac_mode
    iface=$(get_iface)
    ip=$(nmcli -g IP4.ADDRESS device show "$iface" 2>/dev/null | cut -d/ -f1)
    gw=$(nmcli -g IP4.GATEWAY device show "$iface" 2>/dev/null)
    dns=$(nmcli -g IP4.DNS device show "$iface" 2>/dev/null | paste -sd, -)
    mac_mode=$(mac_mode_of "$ssid")

    local info="IP: ${ip:-N/A}\nGateway: ${gw:-N/A}\nDNS: ${dns:-N/A}\nSecurity: ${security:-N/A}\nMAC: $mac_mode\n$BACK"
    local choice
    choice=$(echo -e "$info" | $WOFI --prompt "Info: $ssid")
}

# @1337ernst  󰻞 : copy_password : Copies the saved password to the clipboard and clears
# it after 30 seconds.
# copy_password : Copia la contraseña guardada al portapapeles y lo limpia a los
# 30 segundos.
copy_password() {
    local ssid="$1"
    local pass
    pass=$(nmcli -s -g 802-11-wireless-security.psk connection show "$ssid" 2>/dev/null)
    if [ -z "$pass" ]; then
        notify-send "Wifi" "No saved password for $ssid" -u critical
        return
    fi
    if ! command -v wl-copy > /dev/null 2>&1; then
        notify-send "Wifi" "wl-copy is not installed" -u critical
        return
    fi
    echo -n "$pass" | wl-copy
    notify-send "Wifi" "Password copied (clears in 30s)"
    ( sleep 30; echo -n "" | wl-copy ) & disown
}

# @1337ernst  󰻞 : toggle_mac_random : Switches between random MAC and real MAC for a
# saved network.
# toggle_mac_random : Cambia entre MAC aleatoria y MAC real en una red guardada.
toggle_mac_random() {
    local ssid="$1"
    local current
    current=$(mac_mode_of "$ssid")
    if [ "$current" = "random" ]; then
        nmcli connection modify "$ssid" wifi.cloned-mac-address permanent
        notify-send "Wifi" "Real MAC restored for $ssid"
    else
        nmcli connection modify "$ssid" wifi.cloned-mac-address random
        notify-send "Wifi" "Random MAC enabled for $ssid (applies on reconnect)"
    fi
}

#                           ╭────────────────────────────╮
#                           │           MENUS           │
#                           │            MENUS           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : manage_saved : Lists saved networks. Pick one to forget it,
# or forget all.
# manage_saved : Lista las redes guardadas. Elige una para olvidarla, o olvida todas.
manage_saved() {
    local -a saved
    mapfile -t saved < <(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-11-wireless"{print $1}')

    if [ "${#saved[@]}" -eq 0 ]; then
        notify-send "Wifi" "No saved networks"
        exit 0
    fi

    local menu=""
    for s in "${saved[@]}"; do
        if [ -z "$menu" ]; then menu="$s"; else menu+="\n$s"; fi
    done
    menu+="\n󰆴 Forget ALL\n$BACK"

    local choice
    choice=$(echo -e "$menu" | $WOFI --prompt "Saved networks")

    case "$choice" in
        "󰆴 Forget ALL")
            for s in "${saved[@]}"; do nmcli connection delete "$s" > /dev/null 2>&1; done
            notify-send "Wifi" "All saved networks forgotten"
            ;;
        "$BACK")
            main_menu
            return
            ;;
        "") ;;
        *)
            local sec connected="no"            
            sec=$(nmcli -g 802-11-wireless-security.key-mgmt connection show "$choice" 2> /dev/null)
            nmcli -t -f NAME,TYPE connection show --active | awk -F: -v s="$choice" '$2=="802-11-wireless" && $1==s{f=1} END{exit !f}' && connected="yes"
            device_menu "$choice" "$sec" "$connected" "manage"
            return
            ;;
    esac
    exit 0
}
# @1337ernst  󰻞 : device_menu : Options for one network. They change if it is
# connected or saved.
# device_menu : Opciones de una red. Cambian si esta conectada o guardada. 
device_menu() {
    local ssid="$1" security="$2" connected="$3" back_to="${4:-main}"
    local iface saved_flag mac_mode
    iface=$(get_iface)
    is_saved "$ssid" && saved_flag=1 || saved_flag=0
    mac_mode=$(mac_mode_of "$ssid")

    local opts=""
    if [ "$connected" = "yes" ]; then
        opts="󰖪 Disconnect\n󰋼 Info"
    else
        opts="󰖩 Connect"
    fi
    if [ "$saved_flag" = 1 ]; then
        opts+="\n󰆐 Copy password"
        if [ "$mac_mode" = "random" ]; then
            opts+="\n󰐰 Random MAC: ON (click to restore real)"
        else
            opts+="\n󰐰 Random MAC: OFF (click to enable)"
        fi
        opts+="\n󰆴 Forget"
    fi
    opts+="\n$BACK"

    local choice
    choice=$(echo -e "$opts" | $WOFI --prompt "$ssid")

    case "$choice" in
        "󰖩 Connect") connect_network "$ssid" "$security" ;;
        "󰖪 Disconnect") nmcli device disconnect "$iface" ;;
        "󰋼 Info") show_network_info "$ssid" "$security"; device_menu "$ssid" "$security" "$connected" "$back_to"; return ;;
        "󰆐 Copy password") copy_password "$ssid"; device_menu "$ssid" "$security" "$connected" "$back_to"; return ;;
        "󰐰 Random MAC: ON (click to restore real)"|"󰐰 Random MAC: OFF (click to enable)")
            toggle_mac_random "$ssid"
            ;;
        "󰆴 Forget")
            nmcli connection delete "$ssid" > /dev/null 2>&1
            notify-send "Wifi" "Network $ssid forgotten"
            ;;
        "$BACK")
            if [ "$back_to" = "manage" ]; then
                manage_saved
            else
                main_menu
            fi 
            return
            ;;
    esac
    exit 0
}

#                           ╭────────────────────────────╮
#                           │         MAIN MENU         │
#                           │        MENU PRICIPAL       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : main_menu : Main menu. Shows the networks around you and the options
# to turn Wifi on/off, scan and manage saved networks.
# main_menu : Menu principal. Muestra las redes cercanas y las opciones para encender
# o apagar el Wifi, buscar y manejar las redes guardadas.
main_menu() {
    local wifi_status
    wifi_status=$(nmcli radio wifi)

    if [ "$wifi_status" != "enabled" ]; then
        local choice
        choice=$(echo -e "$TOGGLE_ON\n$BACK\n$EXIT" | $WOFI --prompt "Wifi (off)")
        if [ "$choice" = "$TOGGLE_ON" ]; then
            nmcli radio wifi on
            nmcli device wifi rescan > /dev/null 2>&1
            sleep 1
            main_menu
        elif [ "$choice" = "$BACK" ]; then
            open_swaync
        fi
        exit 0    
    fi

    local -a ssids securities labels
    local i=0
    while IFS=: read -r inuse ssid signal security; do
        [ -z "$ssid" ] && continue

        local icon lock mark
        icon=$(signal_icon "${signal:-0}")
        [ -n "$security" ] && lock=" 󰌾" || lock=""
        [ "$inuse" = "*" ] && mark=" ✓" || mark=""

# @1337ernst  󰻞 : Skip repeated names (same network on several access points).
# Salta nombres repetidos (la misma red en varios puntos de acceso).
        local dup=0
        for existing in "${ssids[@]}"; do
            [ "$existing" = "$ssid" ] && dup=1 && break
        done
        [ "$dup" = 1 ] && continue

        ssids[i]="$ssid"
        securities[i]="${security:---}"
        labels[i]="$icon $ssid$lock$mark"
        i=$((i+1))
    done < <(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list --rescan no)

    local menu=""
    for l in "${labels[@]}"; do
        if [ -z "$menu" ]; then menu="$l"; else menu+="\n$l"; fi
    done
    if [ -n "$menu" ]; then
        menu+="\n$TOGGLE_OFF\n$RESCAN\n$MANAGE\n$BACK\n$EXIT"
    else
        menu="$TOGGLE_OFF\n$RESCAN\n$MANAGE\n$BACK\n$EXIT"
    fi

    local choice
    choice=$(echo -e "$menu" | $WOFI --prompt "Wifi")

    case "$choice" in
        "$TOGGLE_OFF")
            nmcli radio wifi off
            sleep 1
            main_menu
            ;;
        "$RESCAN")
            nmcli device wifi rescan > /dev/null 2>&1
            sleep 1
            main_menu
            ;;
        "$MANAGE")
            manage_saved
            ;;
        "$BACK")
            open_swaync
            ;;
        "$EXIT"|"") exit 0 ;;
        *)
            for idx in "${!labels[@]}"; do
                if [ "${labels[$idx]}" = "$choice" ]; then
                    local connected="no"
                    [[ "${labels[$idx]}" == *" ✓" ]] && connected="yes"
                    device_menu "${ssids[$idx]}" "${securities[$idx]}" "$connected"
                    return
                fi
            done
            ;;
    esac
}

# @1337ernst  󰻞 : Refreshes the scan in the background so the list is ready next time.
# Actualiza la busqueda en segundo plano para que la lista este lista la proxima vez. 
nmcli device wifi rescan > /dev/null 2>&1 &
main_menu
