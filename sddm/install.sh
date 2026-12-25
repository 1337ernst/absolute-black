#!/usr/bin/env bash
# Link the SDDM customizations from dotfiles into the system paths.
# The theme must be installed first (run the author's setup.sh once).
set -euo pipefail
shopt -s nullglob

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME=/usr/share/sddm/themes/sddm-astronaut-theme

if [ ! -d "$THEME" ]; then
  echo "Theme not found at $THEME. Install sddm-astronaut-theme first." >&2
  exit 1
fi

# The greeter runs as user "sddm": let it traverse the path to HERE and read it
p="$(dirname "$HERE")"
while [ "$p" != "/" ] && [ "$p" != "$(dirname "$HOME")" ]; do
  sudo setfacl -m u:sddm:x "$p"
  p="$(dirname "$p")"
done
sudo setfacl -R -m u:sddm:rX "$HERE"

# Abort before touching system files if sddm cannot read the dotfiles
for f in metadata.desktop Themes/absolute-black.conf Backgrounds/login.png; do
  if ! sudo -u sddm test -r "$HERE/$f"; then
    echo "User sddm cannot read $HERE/$f. Nothing was linked." >&2
    exit 1
  fi
done

# Theme files
sudo ln -sfn "$HERE/metadata.desktop" "$THEME/metadata.desktop"
for f in "$HERE"/Themes/*.conf; do
  sudo ln -sfn "$f" "$THEME/Themes/$(basename "$f")"
done
for f in "$HERE"/Backgrounds/*; do sudo ln -sfn "$f" "$THEME/Backgrounds/$(basename "$f")"; done

# SDDM configuration
sudo install -Dm644 "$HERE/sddm.conf" /etc/sddm.conf
sudo mkdir -p /etc/sddm.conf.d
for f in "$HERE"/sddm.conf.d/*.conf; do
  sudo install -Dm644 "$f" "/etc/sddm.conf.d/$(basename "$f")"
done
if [ -f "$HERE/Xsetup" ]; then
  sudo mkdir -p /etc/sddm/scripts
  sudo ln -sfn "$HERE/Xsetup" /etc/sddm/scripts/Xsetup
fi

echo "Done. Restart SDDM or reboot to apply."
