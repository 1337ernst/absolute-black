#!/bin/bash

#                           ╭────────────────────────────╮
#                           │         MEDIA TEXT        │
#                           │       TEXTO DE MEDIA       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Prints the text, tooltip and class of what is playing for the
# waybar media module. Priority: player playing, system audio, player paused.
# Imprime el texto, el tooltip y la clase de lo que suena para el modulo de media de
# waybar. Prioridad: reproductor sonando, audio del sistema, reproductor pausado.

# @1337ernst  󰻞 : Needs: playerctl and pactl.
# Necesita: playerctl y pactl.

#                           ╭────────────────────────────╮
#                           │           CONFIG          │
#                           │       CONFIGURACION        │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Apps ignored in the system audio check (lowercase regex). Browsers
# keep idle streams open, and when they really play they show up through MPRIS.
# Apps ignoradas en la revision del audio del sistema (regex en minusculas). Los
# navegadores dejan streams inactivos abiertos, y cuando suenan de verdad salen por MPRIS.
IGNORED_STREAM_APPS='^(firefox|librewolf|zen|chromium|google chrome|brave|vivaldi)'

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

# @1337ernst  󰻞 : json_escape : Escapes backslashes, quotes, newlines and tabs so the
# JSON never breaks.
# json_escape : Escapa barras, comillas, saltos de linea y tabs para que el JSON
# nunca se rompa.
json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/ }"
    s="${s//$'\t'/ }"
    s="${s//$'\r'/}"
    printf '%s' "$s"
}

# @1337ernst  󰻞 : player_info : Prints "artist - title", or only the title (or only
# the artist) if one of them is missing.
# player_info : Imprime "artista - titulo", o solo el titulo (o solo el artista) si
# falta uno de los dos.
player_info() {
    local artist title
    artist=$(playerctl -p "$1" metadata artist 2>/dev/null)
    title=$(playerctl -p "$1" metadata title 2>/dev/null)
    if [ -n "$artist" ] && [ -n "$title" ]; then
        printf '%s - %s' "$artist" "$title"
    else
        printf '%s' "${title:-$artist}"
    fi
}

# @1337ernst  󰻞 : print_json : Prints the waybar JSON line.
# print_json : Imprime la linea JSON para waybar.
print_json() {
    printf '{"text":"%s", "tooltip":"%s", "class":"%s"}\n' \
        "$(json_escape "$1")" "$(json_escape "$2")" "$3"
}

#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

players=$(playerctl -l 2>/dev/null)

# @1337ernst  󰻞 : 1. Looks first for a player that is really playing
# (skips the Spotify Chromium ones). Highest priority.
# 1. Busca primero un reproductor que este sonando de verdad
# (salta los Chromium de Spotify). Maxima prioridad.
for p in $players; do
    is_spotify_instance "$p" && continue
    if [ "$(playerctl -p "$p" status 2>/dev/null)" = "Playing" ]; then
        info=$(player_info "$p")
        if [ -n "$info" ]; then
            print_json "$info" "$info" "Playing"
            exit 0
        fi
    fi
done

# @1337ernst  󰻞 : 2. No player is playing: check the system audio (local video, mpv
# without MPRIS, games, etc.). Browsers are skipped completely. It outranks a paused player.
# 2. Ningun reproductor suena: revisa el audio del sistema (video local, mpv sin MPRIS,
# juegos, etc.). Los navegadores se saltan por completo. Va por encima de un reproductor pausado.
stream_info=$(pactl list sink-inputs 2>/dev/null | awk -v ignored="$IGNORED_STREAM_APPS" '
    # Called once a whole sink-input block has been read
    function flush(   text) {
        if (done || corked != "no" || app == "") return
        # Skip browsers and other ignored apps
        if (tolower(app) ~ ignored) return
        # Clean the title: drop the mpv suffix, file extension and YouTube id
        sub(/ - mpv$/, "", media)
        sub(/ \[[A-Za-z0-9_-]+\]\.[A-Za-z0-9]+$/, "", media)
        # Ignore empty or generic stream names
        if (media == "" || tolower(media) ~ /^(audiostream|playback|audio stream)$/)
            text = app
        else if (app ~ /^mpv/)
            # For mpv show only the title, without the app name
            text = media
        else
            text = app " - " media
        print text
        done = 1
    }
    /Sink Input #/ { flush(); corked=""; app=""; media="" }
    /Corked:/ { corked=$2 }
    /application\.name = / {
        gsub(/"/, "", $0)
        split($0, a, "= ")
        app = a[2]
    }
    /media\.name = / {
        gsub(/"/, "", $0)
        split($0, a, "= ")
        media = a[2]
    }
    END { flush() }
')

if [ -n "$stream_info" ]; then
    print_json "$stream_info" "$stream_info" "system-audio"
    exit 0
fi

# @1337ernst  󰻞 : 3. Nothing is really playing: only now show a paused player, if any.
# 3. No suena nada de verdad: solo ahora muestra un reproductor pausado, si hay.
for p in $players; do
    is_spotify_instance "$p" && continue
    if [ "$(playerctl -p "$p" status 2>/dev/null)" = "Paused" ]; then
        info=$(player_info "$p")
        if [ -n "$info" ]; then
            print_json "$info (paused)" "$info" "Paused"
            exit 0
        fi
    fi
done

# @1337ernst  󰻞 : 4. Nothing at all, neither playing nor paused.
# 4. Nada de nada, ni sonando ni pausado.
echo '{"text":"", "tooltip":"", "class":"none"}'
