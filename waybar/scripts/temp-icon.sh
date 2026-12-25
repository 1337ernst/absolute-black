#!/usr/bin/env bash
# @1337ernst  󰻞 : Prints the svg path for the cpu temp (waybar image module).
# Imprime la ruta del svg segun la temp del cpu.

#                           ╭────────────────────────────╮
#                           │         SETTINGS          │
#                           │          AJUSTES           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Directory with your svg icons.
# Directorio con tus svg.
ICON_DIR="$HOME/.config/waybar/wb-icons"

# # @1337ernst  󰻞 : AMD: k10temp | Intel: coretemp
# If you use AMD, the value is k10temp. If you use Intel, it is coretemp.
# Si usas AMD, el valor es k10temp. Si usas Intel, es coretemp.
SENSORS="k10temp coretemp"
SENSORS="k10temp coretemp"

# @1337ernst  󰻞 : "min temp in C:svg file", highest first.
# "temp minima:archivo", de mayor a menor.
LEVELS=(
  "100:temp-critical.svg"
  "90:temp-critical.svg"
  "80:temp-critical.svg"
  "70:temp-warm.svg"
  "60:temp-warm.svg"
  "50:temp-snow.svg"
  "40:temp-snow.svg"
)

#                           ╭────────────────────────────╮
#                           │         READ TEMP         │
#                           │         LEER TEMP          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Find the cpu sensor.
# Busca el sensor del cpu.
input=""
for hwmon in /sys/class/hwmon/hwmon*; do
  name=$(cat "$hwmon/name" 2>/dev/null)
  if [[ " $SENSORS " == *" $name "* ]]; then
    input="$hwmon/temp1_input"
    break
  fi
done
[[ -n $input ]] || exit 1

# @1337ernst  󰻞 : Millidegrees to degrees.
# Milesimas a grados.
temp=$(( $(cat "$input") / 1000 ))

#                           ╭────────────────────────────╮
#                           │          LEVELS           │
#                           │          NIVELES           │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : First level that fits wins.
# Gana el primer nivel que cumpla.
for level in "${LEVELS[@]}"; do
  limit=${level%%:*}
  file=${level#*:}
  if (( temp >= limit )); then
    echo "$ICON_DIR/$file"
    break
  fi
done
