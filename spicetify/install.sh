#!/usr/bin/env bash
# Restores the Spicetify "mono" theme from the dotfiles and applies it.
# Restaura el tema "mono" de Spicetify desde los dotfiles y lo aplica.
set -e

DOTS="$HOME/dev/config/dotfiles/spicetify"

#                          ╭────────────────────────────╮
#                          │         THEME LINK        │
#                          │      ENLACE DEL TEMA       │
#                          ╰────────────────────────────╯

# @1337ernst 󰻞 : Link the theme folder from the dotfiles into the Spicetify config.
# Enlaza la carpeta del tema desde los dotfiles a la config de Spicetify.
mkdir -p "$HOME/.config/spicetify/Themes"
ln -sfn "$DOTS/Themes/mono" "$HOME/.config/spicetify/Themes/mono"

#                          ╭────────────────────────────╮
#                          │        PERMISSIONS        │
#                          │          PERMISOS          │
#                          ╰────────────────────────────╯

# @1337ernst 󰻞 : Spicetify needs write access to the Spotify install folder.
# Spicetify necesita permiso de escritura en la carpeta de instalacion de Spotify.
sudo chmod a+wr /opt/spotify /opt/spotify/Apps -R

#                          ╭────────────────────────────╮
#                          │       CONFIGURATION        │
#                          │       CONFIGURACION        │
#                          ╰────────────────────────────╯

# @1337ernst 󰻞 : Spotify paths, active theme and color scheme, and injection options.
# Rutas de Spotify, tema y esquema de color activos, y opciones de inyeccion.
spicetify config spotify_path /opt/spotify/
spicetify config prefs_path "$HOME/.config/spotify/prefs"
spicetify config current_theme mono color_scheme mono
spicetify config inject_css 1 inject_theme_js 1 replace_colors 1 overwrite_assets 1

#                          ╭────────────────────────────╮
#                          │           APPLY            │
#                          │          APLICAR           │
#                          ╰────────────────────────────╯

# @1337ernst 󰻞 : Back up Spotify and apply the theme.
# Hace una copia de Spotify y aplica el tema.
spicetify backup apply
