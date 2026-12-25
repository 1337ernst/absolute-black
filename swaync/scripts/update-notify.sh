#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │          UPDATES          │
#                           │       ACTUALIZACIONES      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Check for pending pacman and AUR updates, and send a desktop
# notification if there are any.
# Revisa si hay actualizaciones pendientes de pacman y del AUR, y manda notificaciones 
# de escritorio si hay.

# @1337ernst  󰻞 : Needs: checkupdates (pacman-contrib), paru and notify-send.
# Necesita: checkupdates (pacman-contrib), paru y notify-send.

#                           ╭────────────────────────────╮
#                           │           COUNT           │
#                           │           CONTEO           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : repo_count : Number of pending updates from the official repos.
# checkupdates syncs a temporary db, so it is safe to run.
# @1337ernst  󰻞 : repo_count : Cantidad de actualizaciones pendientes de los repos
# oficiales.
# checkupdates usa una base de datos temporal, asi que es seguro ejecutarlo.
repo_count=$(checkupdates 2>/dev/null | wc -l)

# @1337ernst  󰻞 : aur_count : Number of pending updates from the AUR.
# aur_count : Cantidad de actualizaciones pendientes del AUR.
aur_count=$(paru -Qua 2>/dev/null | wc -l)

# @1337ernst  󰻞 : total : Repo + AUR updates together.
# total : Actualizaciones del repo + AUR juntas.
total=$((repo_count + aur_count))

#                           ╭────────────────────────────╮
#                           │           NOTIFY          │
#                           │          NOTIFICAR         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Only sends the notification if there is at least 1 update.
# Solo manda la notificacion si hay al menos 1 actualizacion.

# @1337ernst  󰻞 : -a "Updates" : App name shown in the notification.
# -a "Updates" : Nombre de la app en notificaciones.
if [ "$total" -gt 0 ]; then
  notify-send -a "Updates" "Updates available" \
    "Repo: $repo_count | AUR: $aur_count"
fi
