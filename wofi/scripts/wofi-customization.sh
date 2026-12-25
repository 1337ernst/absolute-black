#!/usr/bin/env bash
# @1337ernst  󰻞 : Quick-edit menu. Open your configs, styles and scripts
# (waybar, swaync, wofi etc.) from one place, instead of typing paths in the terminal.
# Adapt it to your setup, or remove the entries you do not need.
# Menu de edicion rapida, abre tus configs, estilos y scripts
# (waybar, swaync, wofi etc.) 
# desde un solo lugar, sin escribir en la terminal. Adaptalo a tu setup o quita
# las rutas que no necesites.

#                               ╭──────────────────╮
#                               |    SETTINGS     |
#                               |     AJUSTES      |
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Editor used to open every file. Change it to yours
# if you don't use nvim.
# Editor con el que se abre cada archivo. Cambialo por el tuyo, en caso de
# que no uses nvim.
EDITOR_CMD="nvim"


# @1337ernst  󰻞 : Wofi config and style for this menu. Adjust the paths
# to your dotfiles.
# Config y estilo de wofi para este menu. Ajusta las rutas a tus dotfiles.
WOFI_CONF="$HOME/dev/config/dotfiles/wofi/customization-config"
WOFI_STYLE="$HOME/dev/config/dotfiles/wofi/customization.css"

# @1337ernst  󰻞 : Wallpaper video and mpv options for mpvpaper.
# Ignore them if you do not use mpvpaper.
# Video del fondo animado y opciones de mpvpaper. Ignoralos si no usas mpvpaper.
WALLPAPER="$HOME/dev/config/dotfiles/wallpaper/live-wallpaper/ll.mp4"
MPV_OPTS="loop no-audio hwdec=nvdec vo=gpu-next gpu-api=vulkan interpolation=no video-sync=display-resample"

# @1337ernst  󰻞 : Actual path of this script (so you don't depend on where you save it).
# Ruta real de este script (para no depender de donde lo guardes).
SCRIPT_PATH="$(readlink -f "$0")"

#                               ╭──────────────────╮
#                               |   MENU OPTIONS  |
#                               |     OPCIONES     |
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Each line is a menu entry. The name must match its case below.
# Cada linea es una entrada de menu. El nombre debe coincidir con su case de abajo.
options=" 󰗼 Exit\n  Dotfiles\n 󱑞 Refresh All Configs\n 󱑞 Refresh All Configs W/HyprPaper\n  Hyprland Config\n  Hypridle Config\n  Hyprlock Config\n  HyprPaper\n  SDDM login config\n  SDDM login style preview\n 󰣇 Fastfetch Script\n 󰣇 Fastfetch Config\n  GTK Settings (nwg-look)\n  GTK 4.0 style\n  Waybar Config\n  Waybar Style\n 󰀻 Wofi Config\n 󰀻 Wofi Config II\n 󰀻 Wofi Style\n 󱨪 Swaync Config\n 󱨪 Swaync Style\n 󱨪 Notify Sound Script\n  Wlogout Layout\n  Wlogout Style\n 󰄛 Kitty Config\n  Starship Config\n  Calcurse Config (Calendar)\n  Customization Script\n  Customization Config\n  Customization Style\n  AppRun Script\n  AppRun Config\n  AppRun Style\n 󰈀 Net Speed Script(ICON WAYBAR)\n 󰈀 Lan Menu Script\n   Wifi Menu Script\n 󰂯 Bluetooth Menu Script\n  Wofi Menu Config\n  Wofi Menu Style\n 󱚿 Password Config\n 󱚿 Password Style\n 󰻂 Media SH Script\n 󰻂 Media Icon SH Script\n 󰢶 Cava Waybar Script\n 󰢶 Cava Terminal Config\n 󰢶 Cava Mini Config\n  Mic Status Script\n   Volume Status Script\n   Pavucontrol Toggle Script\n 󰖕 Weather Script\n 󰖕 Weather Popup Script\n 󱊷 Escape Script"

#                               ╭──────────────────╮
#                               |   LAUNCH MENU   |
#                               |    LANZAR MENU   |
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Shows the menu and saves the chosen entry in "selected"
# Muestra el menu y guarda la entrada elegida en "selected".
selected=$(echo -e "$options" | wofi --conf "$WOFI_CONF" --style "$WOFI_STYLE" --sort-order=default --cache-file=/dev/null)

#                               ╭──────────────────╮
#                               |     ACTIONS     |
#                               |     ACCIONES     |
#                               ╰──────────────────╯

# @1337ernst  󰻞 : Entries go here, one per path or whatever you want to open.
# Keep them grouped so they are easy to read.
# Aqui van las entradas, una por ruta o lo que quieras abrir. Agrupalas para que
# se lean facil.
case "$selected" in 
  *"Exit")
    exit 0
    ;;
  *"Dotfiles")
    nautilus ~/dev/config/dotfiles
    ;;

# @1337ernst  󰻞 : Use it after a change so it shows up. With the live wallpaper (mpvpaper).
# Usalo tras hacer un cambio para que se vea, con el live wallpaper (mpvpaper).
  *"Refresh All Configs") 
    hyprctl reload
    pkill waybar
    waybar & disown
    swaync-client --reload-config
    swaync-client --reload-css
    pkill -x mpvpaper
    pkill -x hyprpaper
    sleep 0.3
    setsid -f mpvpaper -o "$MPV_OPTS panscan=1.0" DP-4 "$WALLPAPER"
    setsid -f mpvpaper -o "loop no-audio hwdec=nvdec vo=gpu-next gpu-api=vulkan interpolation=no" DP-5 "$WALLPAPER"
    setsid -f mpvpaper -o "$MPV_OPTS" DP-1 "$WALLPAPER"
    ;;

# @1337ernst  󰻞 : Use it after a change so it shows up. With the static wallpaper (hyprpaper).
# Usalo tras hacer un cambio para que se vea, con el fondo estatico (hyprpaper).
  *"Refresh All Configs W/HyprPaper")
    pkill hyprpaper
    hyprpaper & disown
    hyprctl reload
    pkill waybar
    waybar & disown
    swaync-client --reload-config
    swaync-client --reload-css
    pkill -x mpvpaper
    sleep 0.3
    ;;
  *"HyprPaper")
    kitty --class kittyconf-popup --hold $EDITOR_CMD ~/.config/hypr/hyprpaper.conf
    ;;
  *"SDDM login config")
     kitty --class kittyconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/sddm/Themes/absolute-black.conf
    ;;
  *"SDDM login style preview")
    kitty --class kittyconf-popup --hold sh -c 'sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/sddm-astronaut-theme'
    ;;
  *"Hyprland Config")
    kitty --class hyprconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/hypr/hyprland.lua
    ;;
  *"Hypridle Config")
  kitty --class hyprconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/hypr/hypridle.conf
    ;;
  *"Hyprlock Config")
  kitty --class hyprconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/hypr/hyprlock.conf
    ;;
  *"Fastfetch Script")
    kitty --class woficonf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/fastfetch/scripts/fastfetch-popup.sh
    ;;
  *"Fastfetch Config")
    kitty --class woficonf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/fastfetch/config.jsonc
    ;; 
  *"Waybar Config")
    kitty --class waybarconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/config.jsonc
    ;;
  *"Waybar Style")
    kitty --class waybarstyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/style.css
    ;;
  *"Wofi Config")
    kitty --class woficonf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/config
    ;;
  *"Wofi Config II")
    kitty --class woficonf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/config-secondary
    ;;
  *"Wofi Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/style.css
    ;;
  *"Swaync Config")
    kitty --class swayncconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/config.json
    ;; 
  *"Swaync Style")
    kitty --class swayncstyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/style.css
    ;;
  *"Kitty Config")
    kitty --class kittyconf-popup --hold $EDITOR_CMD ~/.config/kitty/kitty.conf
    ;;
  *"Starship Config")
    kitty --class starshipconf-popup --hold $EDITOR_CMD ~/.config/starship.toml
    ;;
  *"Calcurse Config (Calendar)")
    kitty --class kittyconf-popup --hold $EDITOR_CMD ~/.config/kitty/calcurse.conf
    ;;
  *"GTK Settings"*)
    nwg-look
    ;;
  *"GTK 4.0 style")
    kitty --class kittyconf-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/gtk-4.0/gtk.css
    ;;
  *"Customization Script")
    kitty --class personalization-popup --hold $EDITOR_CMD "$SCRIPT_PATH"
    ;;
  *"Customization Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/customization-config
    ;;
  *"Customization Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/customization.css
    ;;
  *"AppRun Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/apprun.py
    ;;
  *"AppRun Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/apprun-config
    ;;
  *"AppRun Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/apprun.css
    ;;
  *"Lan Menu Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/lan-menu.sh
    ;;
  *"Wifi Menu Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/wifi-menu.sh
    ;;
  *"Bluetooth Menu Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/bluetooth-menu.sh
    ;;
  *"Wofi Menu Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/config-dmenu
    ;;
  *"Wofi Menu Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/style-dmenu.css
    ;;
  *"Password Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/config-password
    ;;
  *"Password Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wofi/style-password.css
    ;;
  *"Media SH Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/media.sh
    ;;
  *"Media Icon SH Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/media-icon.sh
    ;;
  *"Cava Waybar Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/cava-bar-plain.sh
    ;;
  *"Cava Terminal Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/cava/config-terminal
    ;;
  *"Cava Mini Config")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/cava/waybar_cava_config
    ;;
  *"Mic Status Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/mic-status.sh
    ;;
  *"Net Speed Script"*)
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/net-speed.sh
    ;;
  *"Volume Status Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/vol-status.sh
    ;;
  *"Pavucontrol Toggle Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/toggle-pavucontrol.sh
    ;;
  *"Razer Battery Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/razer-battery.sh
    ;;
  *"Weather Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/weather.sh
    ;;
  *"Weather Popup Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/weather-popup.sh
    ;;
  *"Notify Sound Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/notify-sound.sh
    ;;
  *"Toggle Sound Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/swaync/scripts/toggle-sound.sh
    ;;
  *"Wlogout Layout")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wlogout/layout
    ;;
  *"Wlogout Style")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/wlogout/style.css
    ;;
  *"Escape Script")
    kitty --class wofistyle-popup --hold $EDITOR_CMD ~/dev/config/dotfiles/waybar/scripts/escape-handler.sh
    ;;
  esac

