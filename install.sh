#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │          INSTALL          │
#                           │         INSTALADOR         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Installs the packages and links every config to its place.
# Your old configs are never deleted, they are moved to a backup folder.
# Instala los paquetes y enlaza cada config en su lugar.
# Tus configs viejas nunca se borran, se mueven a una carpeta de respaldo.

# @1337ernst  󰻞 : Usage / Uso:
# ./install.sh               -> packages + configs / paquetes + configs
# ./install.sh --no-packages -> only the configs   / solo las configs

set -euo pipefail

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : DOTS : Where this repo is. BACKUP : Where your old configs go.
# DOTS : Donde esta este repo. BACKUP : A donde van tus configs viejas.
DOTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
CONF="$HOME/.config"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# @1337ernst  󰻞 : FOLDERS : Folders linked as they are to ~/.config.
# FOLDERS : Carpetas que se enlazan completas en ~/.config.
FOLDERS=(hypr waybar swaync wofi wlogout kitty btop cava nvim)

# @1337ernst  󰻞 : FILES : Single files, "file in the repo:where it goes".
# FILES : Archivos sueltos, "archivo en el repo:a donde va".
FILES=(
  "starship/starship.toml:$CONF/starship.toml"
  "gtk-4.0/gtk.css:$CONF/gtk-4.0/gtk.css"
  "fastfetch/config.jsonc:$CONF/fastfetch/config.jsonc"
  "zsh/zshrc:$HOME/.zshrc"
)

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │         AYUDANTES          │
#                           ╰────────────────────────────╯

say()  { printf '\n\033[1m%s\033[0m\n' "$1"; }
info() { printf '  %s\n' "$1"; }

# @1337ernst  󰻞 : ask : Yes or no question. Enter means no.
# ask : Pregunta de si o no. Enter significa no.
ask() {
  local answer=""
  read -r -p "  $1 [y/N] " answer || true
  [[ "$answer" =~ ^[YySs] ]]
}

# @1337ernst  󰻞 : read_list : Reads a package list, skipping comments and empty lines.
# read_list : Lee una lista de paquetes, sin comentarios ni lineas vacias.
read_list() { sed -E 's/#.*//; s/[[:space:]]+//g; /^$/d' "$1"; }

# @1337ernst  󰻞 : link : Links a config. If something was already there, it goes to the
# backup first.
# link : Enlaza una config. Si ya habia algo ahi, primero va al respaldo.
link() {
  local src="$1" dest="$2"
  if [ ! -e "$src" ]; then
    info "skip / se salta: ${src#"$DOTS"/}"
    return 0
  fi
  if [ "$(readlink -f "$dest" 2>/dev/null || true)" = "$(readlink -f "$src")" ]; then
    info "ok: $dest"
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local saved="$BACKUP/${dest#"$HOME"/}"
    mkdir -p "$(dirname "$saved")"
    mv "$dest" "$saved"
    info "backup / respaldo: $saved"
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  info "linked / enlazado: $dest"
}

#                           ╭────────────────────────────╮
#                           │           CHECKS          │
#                           │        COMPROBACIONES      │
#                           ╰────────────────────────────╯

if [ "$(id -u)" -eq 0 ]; then
  echo "Do not run this as root. / No lo ejecutes como root." >&2
  exit 1
fi

if ! command -v pacman >/dev/null; then
  echo "This rice is for Arch Linux. / Este rice es para Arch Linux." >&2
  exit 1
fi

#                           ╭────────────────────────────╮
#                           │          PACKAGES         │
#                           │          PAQUETES          │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : pacman shows the list and asks before installing anything.
# pacman muestra la lista y pregunta antes de instalar.
if [ "${1:-}" != "--no-packages" ]; then
  say "Packages / Paquetes"
  mapfile -t packages < <(read_list "$DOTS/pkglist.txt")
  if ask "Update the system and install ${#packages[@]} packages? / Actualizar el sistema e instalar ${#packages[@]} paquetes?"; then
    sudo pacman -Syu --needed "${packages[@]}"
  fi

  mapfile -t aur < <(read_list "$DOTS/aurlist.txt")
  helper=""
  for h in paru yay; do
    if command -v "$h" >/dev/null; then helper="$h"; break; fi
  done
  if [ -z "$helper" ]; then
    info "No paru or yay found. Install these yourself / Sin paru ni yay. Instala estos tu:"
    info "${aur[*]}"
  elif ask "Install ${#aur[@]} AUR packages with $helper? / Instalar ${#aur[@]} paquetes de AUR con $helper?"; then
    "$helper" -S --needed "${aur[@]}"
  fi
fi

#                           ╭────────────────────────────╮
#                           │           CONFIGS         │
#                           │       CONFIGURACIONES      │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Some scripts use ~/dev/config/dotfiles. If you cloned the repo somewhere
# else, this link makes that path work too.
# Algunos scripts usan ~/dev/config/dotfiles. Si clonaste el repo en otro lugar, este
# enlace hace que esa ruta tambien funcione.
say "Configs / Configuraciones"
link "$DOTS" "$HOME/dev/config/dotfiles"

for folder in "${FOLDERS[@]}"; do
  link "$DOTS/$folder" "$CONF/$folder"
done

for entry in "${FILES[@]}"; do
  link "$DOTS/${entry%%:*}" "${entry#*:}"
done

# @1337ernst  󰻞 : Window theme, icons and font. Asks first, because it changes yours.
# Tema de ventanas, iconos y fuente. Pregunta antes, porque cambia los tuyos.
if command -v gsettings >/dev/null &&
   ask "Use the window theme, icons and font of this rice? / Usar el tema, los iconos y la fuente de este rice?"; then
  schema="org.gnome.desktop.interface"
  if gsettings set "$schema" gtk-theme "Flat-Remix-GTK-Grey-Darkest" &&
     gsettings set "$schema" icon-theme "Papirus-Dark" &&
     gsettings set "$schema" font-name "Hack Nerd Font Bold 11" &&
     gsettings set "$schema" color-scheme "prefer-dark"; then
    info "ok: Flat-Remix-GTK-Grey-Darkest, Papirus-Dark, Hack Nerd Font"
  else
    info "Set them later with nwg-look / Ponlos despues con nwg-look"
  fi
fi

find "$DOTS"/{hypr,waybar,swaync,wofi,fastfetch} -type f \( -name '*.sh' -o -name '*.py' \) \
  -exec chmod +x {} + 2>/dev/null || true

#                           ╭────────────────────────────╮
#                           │           TIMERS          │
#                           │       TEMPORIZADORES       │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Weather every 10 minutes, updates every 3 hours.
# Clima cada 10 minutos, actualizaciones cada 3 horas.
say "Timers / Temporizadores"
for unit in "$DOTS"/systemd/user/*; do
  link "$unit" "$CONF/systemd/user/$(basename "$unit")"
done
if systemctl --user daemon-reload 2>/dev/null &&
   systemctl --user enable --now swaync-weather.timer update-notify.timer 2>/dev/null; then
  info "ok: swaync-weather.timer, update-notify.timer"
else
  info "Enable them later / Activalos despues:"
  info "systemctl --user enable --now swaync-weather.timer update-notify.timer"
fi

#                           ╭────────────────────────────╮
#                           │            DONE           │
#                           │            LISTO           │
#                           ╰────────────────────────────╯

say "Done / Listo"
[ -d "$BACKUP" ] && info "Old configs / Configs viejas: $BACKUP"
cat <<'TXT'

  Before you log in / Antes de iniciar sesion:

  1. Change DP-5, DP-4 and DP-1 to your monitors (run: hyprctl monitors)
     Cambia DP-5, DP-4 y DP-1 por tus monitores (ejecuta: hyprctl monitors)
       hypr/hyprland.lua
       hypr/hyprlock.conf
       waybar/config.jsonc
       wofi/scripts/wofi-smart.sh
       wofi/scripts/wofi-customization.sh

  2. Change the city / Cambia la ciudad:
       swaync/scripts/weather.sh
       swaync/scripts/weather-popup.sh

  3. Use zsh / Usa zsh:  chsh -s /usr/bin/zsh

  Optional / Opcional:  sddm/install.sh  and  spicetify/install.sh
TXT
