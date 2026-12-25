#!/bin/bash

#                           ╭────────────────────────────╮
#                           │     TOGGLE PAVUCONTROL    │
#                           │      SWITCH PAVUCONTROL    │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Script to open or close pavucontrol: closes it if it is already
# open, opens it if not.
# Script para abrir o cerrar pavucontrol: lo cierra si ya esta abierto, lo abre
# si no.

# @1337ernst  󰻞 : Needs: pavucontrol.
# Necesita: pavucontrol.

#                           ╭────────────────────────────╮
#                           │            MAIN           │
#                           │          PRINCIPAL         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Checks if pavucontrol is running.
# Revisa si pavucontrol esta corriendo.
if pgrep -x pavucontrol > /dev/null; then
# @1337ernst  󰻞 : It is open: close it.
# Esta abierto: lo cierra.
  pkill -x pavucontrol
else
# @1337ernst  󰻞 : It is closed: open it.
# Esta cerrado: lo abre.
  pavucontrol &
fi
