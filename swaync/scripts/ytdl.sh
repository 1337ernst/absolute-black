#!/usr/bin/env bash

#                           ╭────────────────────────────╮
#                           │            YTDL           │
#                           │         DESCARGADOR        │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Ask for a link and download it in up to 4K.
# Pide un link y lo descarga hasta en 4K.

# @1337ernst  󰻞 : Downloads go to ~/Videos. The directory is created if it's missing.
# Las descargas van a ~/Videos. Si el directorio no existe, se crea.
dir="$HOME/Videos"
mkdir -p "$dir"

printf "Link: "
read -r url

# @1337ernst  󰻞 : Best video up to 2160p + best audio. If that fails, grab the best
# single file.
# El mejor video hasta 2160p + el mejor audio. Si falla, baja el mejor archivo unico.
yt-dlp -P "$dir" -f "bestvideo[height<=2160]+bestaudio/best" "$url"
