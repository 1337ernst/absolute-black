#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         MEDIA ICON        │
#                           │       ICONO DE MEDIA       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Prints the path of the icon for whatever is playing
# (Spotify, browser, VLC, etc.) for the waybar media module. Prints nothing if no audio.
# Imprime la ruta del icono de lo que se esta reproduciendo
# (Spotify, navegador, VLC, etc.) para el modulo de media de waybar. No imprime nada si
# no hay audio.

# @1337ernst  󰻞 : Needs: playerctl and pactl.
# Necesita: playerctl y pactl.

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : ICON_DIR : Directory with the SVG icons.
# ICON_DIR : Directorio con los iconos SVG.
ICON_DIR="$HOME/dev/config/dotfiles/waybar/media-icons"

#                           ╭────────────────────────────╮
#                           │           HELPERS         │
#                           │          AYUDANTES         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : is_spotify_instance : Checks if this MPRIS instance is a Chromium
# process that belongs to Spotify.
# is_spotify_instance : Revisa si esta instancia MPRIS es un proceso Chromium que
# pertenece a Spotify.
is_spotify_instance() {
    local pid="${1##*.instance}"
    [ -r "/proc/$pid/cmdline" ] && tr '\0' ' ' < "/proc/$pid/cmdline" | grep -qi spotify
}

# @1337ernst  󰻞 : detect_browser_icon : Picks the site icon from the title and artist
# of the player that is playing, not from the tab you are looking at.
# Youtube is the default because its titles never say "youtube".
# detect_browser_icon : Elige el icono del sitio con el titulo y el artista del
# reproductor que suena, no de la pestaña que estas viendo.
# Youtube es el de por defecto porque sus titulos nunca dicen "youtube".
detect_browser_icon() {
    local player="$1"
    local title artist combined

    title=$(playerctl -p "$player" metadata xesam:title 2>/dev/null)
    artist=$(playerctl -p "$player" metadata xesam:artist 2>/dev/null)
    combined=$(echo "$title $artist" | tr '[:upper:]' '[:lower:]')

    case "$combined" in
        *reddit*)
            echo "$ICON_DIR/reddit.svg"
            ;;
        *instagram*)
            echo "$ICON_DIR/instagram.svg"
            ;;
        *tiktok*)
            echo "$ICON_DIR/tiktok.svg"
            ;;
        *)
            echo "$ICON_DIR/youtube.svg"
            ;;
    esac
}


#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Looks for a player that is playing (skips the Spotify Chromium ones).
# Busca un reproductor que este sonando (salta los Chromium de Spotify).
players=$(playerctl -l 2>/dev/null)
active_player=""

if [ -n "$players" ]; then
    for p in $players; do
        if is_spotify_instance "$p"; then continue; fi
        status=$(playerctl -p "$p" status 2>/dev/null)
        if [ "$status" = "Playing" ]; then
            active_player="$p"
            break
        fi
    done
fi

# @1337ernst  󰻞 : Found one: print the icon for that player.
# Encontro uno: imprime el icono de ese reproductor.
if [ -n "$active_player" ]; then
    case "$active_player" in
        spotify*)
            echo "$ICON_DIR/spotify.svg"
            ;;
        *brave*|*firefox*|*chrome*|*chromium*)
            detect_browser_icon "$active_player"
            ;;
        vlc*)
            echo "$ICON_DIR/vlc.svg"
            ;;
        *)
            echo "$ICON_DIR/music.svg"
            ;;
    esac
    exit 0
fi

# @1337ernst  󰻞 : No player is playing: check the system audio instead
# (mpv, a loose audio file, a game, etc.). Takes the LAST active stream, the newest one.
# Ningun reproductor suena: revisa el audio del sistema
# (mpv, un archivo de audio suelto, un juego, etc.). Toma el ULTIMO stream activo,
# el mas nuevo.
active_app=$(pactl list sink-inputs 2>/dev/null | awk '
    /Sink Input #/ { corked=""; app="" }
    /Corked:/ { corked=$2 }
    /application\.name = / {
        gsub(/"/, "", $0)
        split($0, a, "= ")
        app = a[2]
    }
    corked == "no" && app != "" { last_app = app }
    END { print last_app }
')

# @1337ernst  󰻞 : Found an app: print its icon (player.svg for unknown apps).
# Encontro una app: imprime su icono (player.svg para apps desconocidas).
if [ -n "$active_app" ]; then
    case "${active_app,,}" in
        spotify*)
            echo "$ICON_DIR/spotify.svg"
            ;;
        vlc*)
            echo "$ICON_DIR/vlc.svg"
            ;;
        *)
            echo "$ICON_DIR/player.svg"
            ;;
    esac
    exit 0
fi

# @1337ernst  󰻞 : Nothing playing: print an empty line, no icon.
# No suena nada: imprime una linea vacia, sin icono.
echo ""
