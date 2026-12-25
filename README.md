<p align="center">
  <img src="assets/banner.svg" alt="Absolute Black, a complete Hyprland setup for Arch Linux">
</p>

Black is my favorite color, and I think it's the best one to work with. Too many colors only get in the way. Here everything is black and white, so the only thing that stands out is your work.

![Desktop](assets/desktop.png)

## The menus

My favorite part. I designed them one by one with wofi, thinking about the person using them: every common task is a couple of clicks away, with clear options and a way back.

![Menus](assets/menus.png)

| Menu | What it does |
|---|---|
| Launcher | Opens your apps |
| Customization | Opens any config, style or script of the rice from one place |
| AppRun | Shows every open window and lets you kill the one that got stuck |
| Wifi | Scan, connect, copy a saved password, random MAC |
| LAN | Status, renew IP, copy IP, profiles |
| Bluetooth | Scan, pair, connect, trust, forget |

## The rest

| | |
|---|---|
| Window manager | Hyprland, configured in Lua |
| Bar | Waybar |
| Control center | swaync, with weather and quick actions |
| Lock and idle | hyprlock, hypridle |
| Terminal | kitty, zsh, starship |
| Editor | Neovim |
| Power menu | wlogout |
| Also themed | btop, cava, fastfetch, calcurse, Spotify, SDDM |

![Dashboard](assets/dashboard.png)

![Spotify](assets/spotify.png)

![Login](assets/login.png)

## Before you install

You should be comfortable with the terminal and with editing a config file. Everything is commented, so you'll know what each part does.

There is no clipboard history, on purpose. If it's never saved, a password you copied can't be read later.

## Install

```bash
git clone https://github.com/1337ernst/absolute-black.git ~/dev/config/dotfiles
cd ~/dev/config/dotfiles
./install.sh
```

It asks before installing any package, and your old configs are moved to `~/.dotfiles-backup`, not deleted. To link only the configs, run `./install.sh --no-packages`.

What gets installed: [`pkglist.txt`](pkglist.txt) from the official repos and [`aurlist.txt`](aurlist.txt) from the AUR.

## Make it yours

**Monitors.** Mine are `DP-5`, `DP-4` and `DP-1`. Run `hyprctl monitors` and use your names in:

- `hypr/hyprland.lua`
- `hypr/hyprlock.conf`. Don't skip this one, or the lock screen won't show the password field.
- `waybar/config.jsonc`
- `wofi/scripts/wofi-smart.sh`
- `wofi/scripts/wofi-customization.sh`

**City.** Change it in `swaync/scripts/weather.sh` and `swaync/scripts/weather-popup.sh`.

**Apps.** The bar has buttons for the apps I use: Obsidian, VirtualBox, Firefox, LocalSend, OBS, OpenRGB, Discord, Proton Mail, arch-update and OpenLinkHub. Delete the ones you don't have from `waybar/config.jsonc`. Telegram and Proton Mail also start on login, that's in the AUTOSTART section of `hypr/hyprland.lua`.

**Live wallpaper.** The video is too big for GitHub. Save any video you like as `wallpaper/live-wallpaper/ll.mp4`. On AMD or Intel, change `hwdec=nvdec` to `hwdec=auto` in `hypr/hyprland.lua` and `wofi/scripts/wofi-customization.sh`.

## Keys

| Keys | Action |
|---|---|
| `SUPER + Return` | Terminal |
| `SUPER + Space` | Launcher |
| `SUPER + E` | Files |
| `SUPER + Q` | Close window |
| `SUPER + V` | Float window |
| `SUPER + arrows` | Move focus |
| `SUPER + SHIFT + arrows` | Swap windows |
| `SUPER + 1-9` | Workspace |
| `SUPER + SHIFT + 1-9` | Send window to workspace |
| `SUPER + S` / `SUPER + D` | Screenshot: area / full screen |
| `SUPER + Z` | Lock |
| `SUPER + M` | Exit Hyprland |

The full list is in the KEYBINDS section of `hypr/hyprland.lua`.

## Optional themes

Login screen:

```bash
paru -S sddm sddm-astronaut-theme qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg acl
./sddm/install.sh
```

Spotify. Open it and log in once before running this:

```bash
paru -S spotify spicetify-cli
./spicetify/install.sh
```

## Talk to me

If you change something or make it better, I'd like to see what you did.

- Something broken or a question: [open an issue](https://github.com/1337ernst/absolute-black/issues)
- Anything else: [Instagram](https://instagram.com/1337ernst) · [TikTok](https://tiktok.com/@1337ernst) · [YouTube](https://youtube.com/@1337ernst)

## Credits

- Neovim runs on [NvChad](https://github.com/NvChad/NvChad)
- The login theme is a modified [sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) by Keyitdev, GPL-3.0
- The btop theme started from btop's own grayscale theme, by aristocratos
- Window theme: [Flat Remix GTK](https://github.com/daniruiz/flat-remix-gtk) by Daniel Ruiz. Desktop icons: [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
- Icons from [Nerd Fonts](https://www.nerdfonts.com/cheat-sheet), [Dashboard Icons](https://dashboardicons.com/) and [Icônes](https://icones.js.org/)
- I didn't make the wallpapers, they belong to their artists. If one is yours and you want credit or want it removed, open an issue.
