#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │          WEATHER          │
#                           │            CLIMA           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Gets the current weather and a 3-day forecast, and shows it in the
# swaync control center.
# Obtiene el clima actual y el pronostico de 3 dias, y lo muestra en el centro de control
# de swaync.

# @1337ernst  󰻞 : It writes the text into four swaync labels, each sized separately in
# style.css:
# Escribe el texto en cuatro labels de swaync, cada uno con su tamaño en style.css:
#   label#weather      -> big icon + temperature     / icono grande + temperatura
#   label#weatherdesc  -> description + location     / descripcion + ubicacion
#   label#weatherdays  -> day names row              / fila con los nombres de los dias
#   label#weathericons -> icon + max/min per day row / fila con icono + max/min de cada dia

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : LOCATION : City to get the weather for. Change it to see another place.
# LOCATION : Ciudad de la que se obtiene el clima. Cambiala para ver otro lugar.
LOCATION="Penonomé"

# @1337ernst  󰻞 : CONFIG : Path to the swaync config where the labels live.
# CONFIG : Ruta del config de swaync donde estan los labels.
CONFIG="$HOME/.config/swaync/config.json"

# @1337ernst  󰻞 : Downloads the weather as JSON. If it fails or takes more than 10
# seconds, the script stops.
# Descarga el clima en JSON. Si falla o tarda mas de 10 segundos, el script se detiene.
WEATHER=$(curl -sf --max-time 10 "https://wttr.in/${LOCATION}?format=j1") || exit 1

#                           ╭────────────────────────────╮
#                           │            ICONS          │
#                           │            ICONOS          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : icon_for : Turns a weather description (like "Sunny") into an icon.
# icon_for : Convierte una descripcion del clima (como "Sunny") en un icono.

# @1337ernst  󰻞 : The first match wins, so the order matters. If nothing matches,
# it shows a cloud.
# Gana el primer match, asi que el orden importa. Si nada coincide, muestra una nube.
shopt -s nocasematch
icon_for() {

  local desc="$1"
  case "$desc" in
    *Sunny*|*Clear*)          echo $'\U000F0599' ;; # mdi-weather-sunny
    *Partly*loud*)            echo $'\U000F0595' ;; # mdi-weather-partly-cloudy
    *Cloudy*|*Overcast*)      echo $'\U000F0590' ;; # mdi-weather-cloudy
    *"Light rain"*|*Drizzle*) echo $'\U000F0597' ;; # mdi-weather-rainy
    *Rain*|*Shower*)          echo $'\U000F0596' ;; # mdi-weather-pouring
    *Thunder*)                echo $'\U000F0593' ;; # mdi-weather-lightning
    *Fog*|*Mist*|*Haze*)      echo $'\U000F0591' ;; # mdi-weather-fog
    *)                        echo $'\U000F0590' ;; # fallback: cloudy
  esac
}
  
#                           ╭────────────────────────────╮
#                           │            DATA           │
#                           │            DATOS           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : If there is no data, it shows "N/A". Otherwise it builds the four texts.
# Si no hay datos, muestra "N/A". Si hay, arma los cuatro textos.
if [ -z "$WEATHER" ]; then
  T1="N/A"; T2=" "; T3=" "; T4=" "
else
  
# @1337ernst  󰻞 : TEMP, DESC, ICON : Current temperature, description and icon.
# TEMP, DESC, ICON : Temperatura actual, descripcion e icono.
  TEMP=$(echo "$WEATHER" | jq -r '.current_condition[0].temp_C')
  DESC=$(echo "$WEATHER" | jq -r '.current_condition[0].weatherDesc[0].value')
  ICON=$(icon_for "$DESC")
  NOW=$(date +%s)
  SUNRISE=$(date -d "$(echo "$WEATHER" | jq -r '.weather[0].astronomy[0].sunrise')" +%s)
  SUNSET=$(date -d "$(echo "$WEATHER" | jq -r '.weather[0].astronomy[0].sunset')" +%s)
  if [ "$NOW" -lt "$SUNRISE" ] || [ "$NOW" -ge "$SUNSET" ]; then
    case "$ICON" in
      $'\U000F0599') ICON=$'\U000F0594' ;; # sol -> luna
      $'\U000F0595') ICON=$'\U000F0F31' ;; # sol con nube -> luna con nube
    esac
  fi

# @1337ernst  󰻞 : Per-day data (today + next 2 days): max, min and icon.
# Datos de cada dia (hoy + los 2 siguientes): maxima, minima e icono.

# @1337ernst  󰻞 : The icon uses the midday slot (index 4 = ~12:00) as the representative
# condition for that day.
# El icono usa la hora de mediodia (indice 4 = ~12:00) como condicion representativa del
# dia.
  for i in 0 1 2; do
    MAX[$i]=$(echo "$WEATHER" | jq -r ".weather[$i].maxtempC")
    MIN[$i]=$(echo "$WEATHER" | jq -r ".weather[$i].mintempC")
    DAYDESC=$(echo "$WEATHER" | jq -r ".weather[$i].hourly[4].weatherDesc[0].value")
    DAYICON[$i]=$(icon_for "$DAYDESC")
  done

# @1337ernst  󰻞 : Day names in English (LC_ALL=C). The first one is always "Today".
# Nombres de los dias en ingles (LC_ALL=C). El primero siempre es "Today".
  DAY1=$(LC_ALL=C date -d "$(echo "$WEATHER" | jq -r '.weather[1].date')" +%A)
  DAY2=$(LC_ALL=C date -d "$(echo "$WEATHER" | jq -r '.weather[2].date')" +%A)

# @1337ernst  󰻞 : T1 label#weather   -> icon + temperature / icono + temperatura
# T2 label#weatherdesc                -> description + city / descripcion + ciudad
# T3 label#weatherdays                -> day names          / nombres de los dias
# T4 label#weathericons               -> icon + max/min per day / icono + max/min de cada dia
  T1="${ICON} ${TEMP}°C"
  T2="${DESC} - Penonome"
  T3=$(printf '%-11s%-11s%s' "Today" "$DAY1" "$DAY2")
  T4=$(printf '%s %-9s%s %-9s%s %s' \
    "${DAYICON[0]}" "${MAX[0]}/${MIN[0]}" \
    "${DAYICON[1]}" "${MAX[1]}/${MIN[1]}" \
    "${DAYICON[2]}" "${MAX[2]}/${MIN[2]}")
fi

#                           ╭────────────────────────────╮
#                           │           UPDATE          │
#                           │        ACTUALIZACION       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : upd : Changes only the "text" line of one label in config.json.
# upd : Cambia solo la linea "text" de un label en config.json.
# Comments, indentation and key order in the file are left untouched.
# Los comentarios, la indentacion y el orden del archivo no se tocan.
upd() {
  local v=${2//\\/\\\\}
  v=${v//\"/\\\"}
  v=${v//\\/\\\\}
  v=${v//&/\\&}
  v=${v//|/\\|}
  sed -i --follow-symlinks "/\"label#$1\": {/,/}/ s|\"text\": \".*\"|\"text\": \"$v\"|" "$CONFIG"
}

# @1337ernst  󰻞 : Writes each text into its label.
# Escribe cada texto en su label.
upd weather "$T1"
upd weatherdesc "$T2"
upd weatherdays "$T3"
upd weathericons "$T4"
