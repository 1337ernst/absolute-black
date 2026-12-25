#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │        NOTIFY SOUND       │
#                           │  SONIDO DE NOTIFICACIONES  │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Plays a sound on each notification, unless muted with toggle-sound.sh.
# Reproduce un sonido en cada notificacion, a menos que se silencie con toggle-sound.sh.

# @1337ernst  󰻞 : Stops here if the mute file exists.
# Se detiene aqui si existe el archivo de silencio.
[ -f "$HOME/.cache/swaync-mute" ] && exit 0

# @1337ernst  󰻞 : Plays the sound (audio only, no window). Change the path to use
# another sound.
# Reproduce el sonido (solo audio, sin ventana). Cambia la ruta para usar otro sonido.
mpv --no-video --really-quiet ~/dev/config/dotfiles/swaync/sounds/adult.mp3
