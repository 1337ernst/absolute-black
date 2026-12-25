#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │          WEATHER          │
#                           │            CLIMA           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Opens a small terminal window with the full weather forecast.
# Abre una ventana de la terminal pequeña con el pronostico del clima completo.

# --class weather-popup : Name of the window, so hyprland can apply its own rules
# (size, position).
# --class weather-popup : Nombre de la ventana, para que hyprland le aplique sus reglas
# (tamaño, posicion).

# --hold : Keeps the window open after the forecast is shown.
# --hold : Mantiene la ventana abierta despues de mostrar el pronostico

# wttr.in/Penonomé : Forecast for this city. Change the name to see another place.
# wttr.in/Penonomé : Pronostico de esta ciudad. Cambia el nombre para ver otro lugar.
kitty --class weather-popup --hold sh -c 'curl -s "wttr.in/Penonomé"'
