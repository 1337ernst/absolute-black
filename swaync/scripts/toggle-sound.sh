#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │        TOGGLE SOUND       │
#                           │       ALTERNAR SONIDO      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Turns the notification sound on or off each time it runs.
# Activa y desactiva el sonido de las notificaciones cada vez que se ejecuta.

# @1337ernst  󰻞 : flag : File that marks the sound as muted. If it exists,
# the sound is off.
# flag : Archivo que marca el sonido como silenciado. Si existe, el sonido esta apagado.
flag="$HOME/.cache/swaync-mute"

# @1337ernst  󰻞 : If the file exists, it deletes it (sound on). If not,
# it creates it (sound off).
# Si el archivo existe, lo borra (sonido encendido). Si no, lo crea (sonido apagado).
if [ -f "$flag" ]; then
    rm "$flag"
else
    touch "$flag"
fi
