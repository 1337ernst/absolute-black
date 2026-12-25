#!/bin/bash


#                           ╭────────────────────────────╮
#                           │      BLUETOOTH MENU       │
#                           │     MENU DE BLUETOOTH      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Wofi menu to manage Bluetooth: turn it on/off, scan, connect, pair
# and forget devices.
# Menu de wofi para manejar Bluetooth: encender/apagar, buscar, conectar, emparejar
# y olvidar dispositivos.

# @1337ernst  󰻞 : Needs: bluetoothctl, wofi, swaync-client and notify-send.
# Necesita: bluetoothctl, wofi, swaync-client y notify-send.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

ICON_TOGGLE_ON="󰂲 Turn off Bluetooth"
ICON_TOGGLE_OFF="󰖩 Turn on Bluetooth"
RESCAN="󰑐 Scan for devices"
MANAGE="󰀻 Manage paired devices"
BACK="󱞳 Back"
EXIT="󰗼 Exit"

# @1337ernst  󰻞 : WOFI : Command that opens every menu with your wofi config and style.
# WOFI : Comando que abre todos los menus con tu config y estilo de wofi.
WOFI="wofi --conf $HOME/.config/wofi/config-dmenu --style $HOME/.config/wofi/style-dmenu.css --dmenu --sort-order=default --cache-file=/dev/null --hide-search"

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
 #                          │          AYUDANTES         │
#                           ╰────────────────────────────╯

open_swaync() {
    swaync-client -t -sw
}

get_icon() {
    local mac="$1"
    local icon
    icon=$(bluetoothctl info "$mac" | grep "Icon:" | awk '{print $2}')
    case "$icon" in
        audio-card|audio-headset|audio-headphones) echo "󰋋" ;;
        input-mouse) echo "󰍽" ;;
        input-keyboard) echo "󰌌" ;;
        phone) echo "󰄜" ;;
        *) echo "󰂱" ;;
    esac
}

is_paired() {
    bluetoothctl info "$1" | grep -q "Paired: yes"
}

is_trusted() {
    bluetoothctl info "$1" | grep -q "Trusted: yes"
}

get_battery() {
    local mac="$1" batt
    batt=$(bluetoothctl info "$mac" | grep "Battery Percentage" | grep -oP '\(\K[0-9]+(?=\))')
    [ -n "$batt" ] && echo "${batt}%" || echo "N/A"
}

discoverable_status() {
    bluetoothctl show | grep "Discoverable:" | awk '{print $2}'
}

confirm_pair() {
    local name="$1"
    local choice
    choice=$(echo -e "󰂱 Yes, pair\n$BACK" | $WOFI --prompt "Pair: $name")
    if [ "$choice" = "$BACK" ]; then
        open_swaync
        return 1
    fi
    [ "$choice" = "󰂱 Yes, pair" ]
}

show_device_info() {
    local mac="$1" name="$2"
    local mtype battery trusted paired
    mtype=$(bluetoothctl info "$mac" | grep "Icon:" | awk '{print $2}')
    battery=$(get_battery "$mac")
    is_trusted "$mac" && trusted="Yes" || trusted="No"
    is_paired "$mac" && paired="Yes" || paired="No"

    local info="MAC: $mac\nType: ${mtype:-N/A}\nBattery: $battery\nPaired: $paired\nTrusted: $trusted\n$BACK"
    local choice
    choice=$(echo -e "$info" | $WOFI --prompt "Info: $name")
    [ "$choice" = "$BACK" ] && open_swaync
}

toggle_trust() {
    local mac="$1"
    if is_trusted "$mac"; then
        bluetoothctl untrust "$mac" > /dev/null 2>&1
        notify-send "Bluetooth" "Trust removed"
    else
        bluetoothctl trust "$mac" > /dev/null 2>&1
        notify-send "Bluetooth" "Device marked as trusted"
    fi
}

#                           ╭────────────────────────────╮
#                           │           MENUS           │
#                           │           MENUS            │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : pair_device : Pairs after confirming. Errors are saved in 
# /tmp/bt-menu.log.
# pair_device : Empareja despues de confirmar. Los errores se guardan en /tmp/bt-menu.log.
pair_device() {
    local mac="$1" name="$2"
    confirm_pair "$name" || return
    if bluetoothctl pair "$mac" > /tmp/bt-menu.log 2>&1; then
        notify-send "Bluetooth" "Paired with $name"
    else
        notify-send "Bluetooth" "Failed to pair with $name" -u critical
    fi
}

# @1337ernst  󰻞 : manage_paired : Lists paired devices. Pick one to forget it,
# or forget all.
# manage_paired : Lista de dispositivos emparejados. Elige uno para olvidarlo, o olvida todos
manage_paired() {
    local -a paired_macs paired_names
    local i=0
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        mac=$(echo "$line" | awk '{print $2}')
        name=$(echo "$line" | cut -d' ' -f3-)
        paired_macs[i]="$mac"
        paired_names[i]="$name"
        i=$((i+1))
    done < <(bluetoothctl devices Paired)

    if [ "${#paired_macs[@]}" -eq 0 ]; then
        notify-send "Bluetooth" "No paired devices"
        main_menu
    fi

    local menu=""
    for n in "${paired_names[@]}"; do
        if [ -z "$menu" ]; then menu="$n"; else menu+="\n$n"; fi
    done
    menu+="\n󰆴 Forget ALL\n$BACK"

    local choice
    choice=$(echo -e "$menu" | $WOFI --prompt "Paired devices")

    case "$choice" in
        "󰆴 Forget ALL")
            for m in "${paired_macs[@]}"; do bluetoothctl remove "$m" > /dev/null 2>&1; done
            notify-send "Bluetooth" "All paired devices were forgotten"
            ;;
        "$BACK")
            main_menu
            ;;
        "") ;;
          *)
            for idx in "${!paired_names[@]}"; do
                if [ "${paired_names[$idx]}" = "$choice" ]; then
                    device_menu "${paired_macs[$idx]}" "$choice" manage
                fi
            done
            ;;
    esac
    exit 0
}

# @1337ernst  󰻞 : device_menu : Options for one device. They change if 
# it is paired or not.
# device_menu : Opciones de un dispositivo. Cambian si esta emparejado o no.
device_menu() {
    local mac="$1" name="$2" from="$3"
    local connected paired trusted

    if is_paired "$mac"; then
        paired="yes"
        connected=$(bluetoothctl info "$mac" | grep "Connected:" | awk '{print $2}')
        is_trusted "$mac" && trusted="yes" || trusted="no"
    else
        paired="no"
        connected="no"
    fi

    local opts=""
    if [ "$paired" = "no" ]; then
        opts="󰂱 Pair\n󰋼 Info\n$BACK"
    else
        if [ "$connected" = "yes" ]; then
            opts="󰂲 Disconnect"
        else
            opts="󰂯 Connect"
        fi
        if [ "$trusted" = "yes" ]; then
            opts+="\n󰐴 Trusted: ON (click to remove)"
        else
            opts+="\n󰐳 Trusted: OFF (click to enable)"
        fi
        opts+="\n󰆴 Forget\n$BACK"
    fi

    local choice
    choice=$(echo -e "$opts" | $WOFI --prompt "$name")

    case "$choice" in
        "󰂱 Pair") pair_device "$mac" "$name" ;;
        "󰂯 Connect") bluetoothctl connect "$mac" > /dev/null 2>&1 ;;
        "󰂲 Disconnect") bluetoothctl disconnect "$mac" > /dev/null 2>&1 ;;
        "󰋼 Info") show_device_info "$mac" "$name"; device_menu "$mac" "$name"; return ;;
        "󰐴 Trusted: ON (click to remove)"|"󰐳 Trusted: OFF (click to enable)")
            toggle_trust "$mac"
            ;;
        "󰆴 Forget")
            bluetoothctl remove "$mac" > /dev/null 2>&1
            notify-send "Bluetooth" "$name forgotten"
            ;;
        "$BACK")
            if [ "$from" = "manage" ]; then manage_paired; else main_menu; fi
            ;;
    esac
    exit 0
}

#                           ╭────────────────────────────╮
#                           │         MAIN MENU         │
#                           │       MENU PRINCIPAL       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : main_menu : Main menu. Shows your devices and the options to turn
# Bluetooth on/off, scan, manage paired devices and change visibility.
# main_menu : Menu principal. Muestra tus dispositivos y las opciones para encender o
# apagar Bluetooth, buscar, manejar emparejados y cambiar la visibilidad.
main_menu() {
    local bt_status
    bt_status=$(bluetoothctl show | grep "Powered:" | awk '{print $2}')

    if [ "$bt_status" != "yes" ]; then
        local choice
        choice=$(echo -e "$ICON_TOGGLE_OFF\n$BACK\n$EXIT" | $WOFI --prompt "Bluetooth (off)")
        if [ "$choice" = "$ICON_TOGGLE_OFF" ]; then
            bluetoothctl power on
            sleep 1
            main_menu
        elif [ "$choice" = "$BACK" ]; then
            open_swaync
        fi
        exit 0
    fi

    local disc_status disc_label
    disc_status=$(discoverable_status)
    if [ "$disc_status" = "yes" ]; then
        disc_label="󰐝 Visible: ON (click to hide)"
    else
        disc_label="󰐞 Visible: OFF (click to show)"
    fi

    local -a macs labels
    local i=0
    while IFS= read -r line; do
        [ -z "$line" ] && continue
        mac=$(echo "$line" | awk '{print $2}')
        name=$(echo "$line" | cut -d' ' -f3-)
        icon=$(get_icon "$mac")
        connected=$(bluetoothctl info "$mac" | grep "Connected:" | awk '{print $2}')
        [ "$connected" = "yes" ] && mark=" ✓" || mark=""
        macs[i]="$mac"
        labels[i]="$icon $name$mark"
        i=$((i+1))
    done < <(bluetoothctl devices)

    local menu=""
    for l in "${labels[@]}"; do
        if [ -z "$menu" ]; then menu="$l"; else menu+="\n$l"; fi
    done
    if [ -n "$menu" ]; then
        menu+="\n$ICON_TOGGLE_ON\n$RESCAN\n$MANAGE\n$disc_label\n$BACK\n$EXIT"
    else
        menu="$ICON_TOGGLE_ON\n$RESCAN\n$MANAGE\n$disc_label\n$BACK\n$EXIT"
    fi

    local choice
    choice=$(echo -e "$menu" | $WOFI --prompt "Bluetooth")

    case "$choice" in
        "$ICON_TOGGLE_ON")
            bluetoothctl power off
            sleep 1
            main_menu
            ;;
        "$RESCAN")
            bluetoothctl --timeout 4 scan on > /dev/null 2>&1
            main_menu
            ;;
        "$MANAGE")
            manage_paired
            ;;
        "󰐝 Visible: ON (click to hide)")
            bluetoothctl discoverable off > /dev/null 2>&1
            main_menu
            ;;
        "󰐞 Visible: OFF (click to show)")
            bluetoothctl discoverable on > /dev/null 2>&1
            main_menu
            ;;
        "$BACK")
            open_swaync
            ;;
        "$EXIT"|"") exit 0 ;;
        *)
            for idx in "${!labels[@]}"; do
                if [ "${labels[$idx]}" = "$choice" ]; then
                    device_menu "${macs[$idx]}" "${labels[$idx]#* }"
                    return
                fi
            done
            ;;
    esac
}

main_menu
