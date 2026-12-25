#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │         FOCUS APP         │
#                           │        ENFOCAR APP         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Focuses the window of the app that sent the notification.
# Enfoca la ventana de la app que mando la notificacion.

# @1337ernst  󰻞 : Saves the time, app name and desktop entry in a log, to help
# find problems.
# Guarda la hora, el nombre de la app y su entrada de escritorio en un log, para
# encontrar errores.
echo "$(date +%T) app=$SWAYNC_APP_NAME entry=$SWAYNC_DESKTOP_ENTRY" >> /tmp/focus-app.log

# @1337ernst  󰻞 : Window class to focus. Uses the desktop entry, or the app name if
# there is none.
# Clase de la ventana a enfocar. Usa la entrada de escritorio, o el nombre de la app
# si no hay.
class="${SWAYNC_DESKTOP_ENTRY:-$SWAYNC_APP_NAME}"
[ -z "$class" ] && exit 0

# @1337ernst  󰻞 : Focuses the window with that class (upper or lower case) and saves
# the result in the log.
# Enfoca la ventana con esa clase (mayusculas o minusculas) y guarda el
# resultado en el log.
hyprctl dispatch focuswindow "class:(?i)^${class}$" >> /tmp/focus-app.log 2>&1
