
--                           ╭────────────────────────────╮
--                           │          MONITORS         │
--                           │          MONITORES         │
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : Monitors. Each line is: name, resolution@refresh rate, position, scale.
-- DP-4 is rotated (transform,1) and sits to the left of DP-5, DP-1 is below DP-5.
-- To find your monitor names, resolutions and positions,
-- run in the terminal: hyprctl monitors
-- Monitores. Cada línea es: nombre, resolución@tasa de refresco, posición, escala.
-- DP-4 está rotado (transform,1) y queda a la izquierda de DP-5,
-- DP-1 queda debajo de DP-5.
-- Para ver los nombres, resoluciones y posiciones de tus monitores,
-- ejecuta en la terminal: hyprctl monitors

hl.monitor({ output = "DP-5", mode = "2560x1440@240", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-4", mode = "2560x1440@240", position = "-1440x0", scale = 1, transform = 1 })
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x1440", scale = 1 })


--                           ╭────────────────────────────╮
--                           │          PROGRAMS         │
--                           │         PROGRAMAS          │
--                           ╰────────────────────────────╯

local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "wofi --show drun"
local mainMod     = "SUPER"

--                           ╭────────────────────────────╮
--                           │   ENVIRONMENT VARIABLES   │
--                           │    VARIABLES DE ENTORNO    │
--                           ╰────────────────────────────╯

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("GDK_WAYLAND_DISABLE", "ext_background_effect_manager_v1")

--                           ╭────────────────────────────╮
--                           │         AUTOSTART         │
--                           │     INICIO AUTOMATICO      │
--                           ╰────────────────────────────╯

hl.on("hyprland.start", function()
hl.exec_cmd("telegram")
hl.exec_cmd("hyprpaper")
hl.exec_cmd("swaync")
hl.exec_cmd("hypridle")
hl.exec_cmd("hyprsunset")
hl.exec_cmd("waybar")
hl.exec_cmd("flatpak run me.proton.Mail")
hl.exec_cmd("dbus-update-activation-environment --systemd --all")
hl.exec_cmd("/usr/lib/xdg-desktop-portal-hyprland")

 
-- @1337ernst  󰻞 : mpvpaper is what I use for live wallpaper.
-- To change one, look for the file name in the wallpaper directory
--  (wallpaper/live-wallpaper) and replace it in the lines below.
-- Also change the monitor name in the Customization script in the
-- "refresh all config" section (Customization menu button on the waybar),
-- or open it in the terminal : ~/dev/config/dotfiles/wofi/scripts/wofi-customization.sh .
-- mpvpaper es lo que uso para los live wallpaper, para cambiar uno busca el nombre,
-- del archivo en el directorio wallpaper (wallpaper/live-wallpaper) y reemplazalo en
-- las lineas de abajo, Cambia tambien el nombre del monitor en el
-- Customization script, en la seccion de "refresh all config",
-- (boton del menu de Customization en waybar), o abrelo en la terminal :
-- ~/dev/config/dotfiles/wofi/scripts/wofi-customization.sh .

hl.exec_cmd('mpvpaper DP-4 ~/dev/config/dotfiles/wallpaper/live-wallpaper/ll.mp4 -o "loop no-audio panscan=1.0 hwdec=nvdec vo=gpu-next gpu-api=vulkan interpolation=no video-sync=display-resample"')
hl.exec_cmd('mpvpaper DP-5 ~/dev/config/dotfiles/wallpaper/live-wallpaper/ll.mp4 -o "loop no-audio hwdec=nvdec vo=gpu-next gpu-api=vulkan interpolation=no video-sync=display-resample"')
hl.exec_cmd('mpvpaper DP-1 ~/dev/config/dotfiles/wallpaper/live-wallpaper/ll.mp4 -o "loop no-audio hwdec=nvdec vo=gpu-next gpu-api=vulkan interpolation=no video-sync=display-resample"')
end)


--                           ╭────────────────────────────╮
--                           |   WINDOW AND LAYER RULES  |
--                           |  REGLAS DE VENTANA Y CAPA  |
--                           ╰────────────────────────────╯

-- 1337ernst  󰻞 : Window rules. Here you adjust the size, position and behavior of 
-- specific windows. float on = floating window, center on = centered,
-- size = width height in pixels, move = x y position, opacity = active inactive. 
-- Match windows by their class.
-- Reglas de ventana. Aquí ajustas el tamaño, la posición y el comportamiento de
-- ventanas específicas. float on = ventana flotante, center on = centrada,
-- size = ancho alto en píxeles, move = posición x y, opacity = activa inactiva.
-- Las ventanas se identifican por su clase.

-- @1337ernst  󰻞 : Ignore maximize request from apps, so windows keep their tiling layout.
-- Ignora las peticiones de maximizar de las apps, para que mantengan su disposicion en
-- mosaico.
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- @1337ernst  󰻞 : Pavucontrol opacity and window settings.
-- Opacidad y Ajuste de ventana de pulseaudio pavucontrol.
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, float = true })
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, size = "600 400" })
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, move = "180 52" })
hl.window_rule({ match = { class = "^(org.pulseaudio.pavucontrol)$" }, opacity = "0.85 0.85" })

-- @1337ernst  󰻞 : Fastfetch of SwayNC button.
-- Boton de fastfetch en SwayNC.
hl.window_rule({ match = { class = "^(fastfetch-popup)$" }, float = true, center = true, size = "940 499" })
hl.window_rule({ match = { class = "^(cava-popup)$" }, float = true, center = true, size = "940 440" })
hl.window_rule({ match = { class = "^(unimatrix-popup)$" }, float = true, center = true, size = "600 670" })
hl.window_rule({ match = { class = "^(lavat-popup)$" }, float = true, center = true, size = "680 300" })
hl.window_rule({ match = { class = "^(btop-popup)$" }, float = true, center = true, size = "900 540" })

-- @1337ernst  󰻞 : Spotify and nautilus opacity.
-- Opacidad de spotify y nautilus.
hl.window_rule({ match = { class = "^[Ss]potify$" }, opacity = "0.75 0.75" })
hl.window_rule({ match = { class = "^org\\.gnome\\.Nautilus$" }, opacity = "0.75 0.75" })

-- @1337ernst  󰻞 : Layer rules (SwayNC y wofi)
-- Reglas de capa (SwayNC y wofi)
hl.layer_rule({ name = "swaync-notif-blur", match = { namespace = "swaync-notification-window" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "swaync-panel-blur", match = { namespace = "swaync-control-center" }, blur = true, ignore_alpha = 0.4 })
hl.layer_rule({ name = "wofi-blur", match = { namespace = "wofi" }, blur = true, ignore_alpha = 0.4 })


--                           ╭────────────────────────────╮
--                           |       LOOK AND FEEL       |
--                           |    APARIENCIA Y ESTILO     |
--                           ╰────────────────────────────╯

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 5,
        border_size = 1,
        col = {
            active_border = "rgba(000000ff)",
            inactive_border = "rgba(000000ff)",
        },
        resize_on_border = false,
        allow_tearing = false,
        layout = "dwindle",
    },

    decoration = {
        dim_around = 0.6,
        rounding = 12,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled = true,
            range = 14,
            render_power = 4,
            color = "rgba(1a1a1aee)",
        },
        blur = {
    enabled = true,
    size = 10,
    passes = 3,
    vibrancy = 0.05,
    vibrancy_darkness = 0,
    brightness = 0.8,
    contrast = 1.0,
    noise = 0,
    xray = false,
},
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        focus_on_activate = true,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
    },

    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = false,
        },
    },
})

-- Zoom
local zoom = 1.0

local function set_zoom(z)
    zoom = math.max(1.0, z)
    hl.config({ cursor = { zoom_factor = zoom } })
end

-- @1337ernst  󰻞 : Animation curves.
-- Curvas de animacion.
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5}, {0.75, 1} } })
hl.curve("quick", { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })
hl.curve("smoothDecel", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1} } })

-- @1337ernst  󰻞 : Animations.
-- Animations.
hl.animation({ leaf = "global", enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 3, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 3, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 4, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 3, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 3, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 3, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 5, bezier = "easeOutQuint", style = "slide" })
--                           ╭────────────────────────────╮
--                           |          KEYBINDS         |
--                           |      ATAJOS DE TECLADO     |
--                           ╰────────────────────────────╯

-- @1337ernst  󰻞 : My binds are somewhat different from the default Hyprland config.
-- Check them before pressing keys, and change them to your liking.
-- Mis binds son algo distintos a los del config por defecto de Hyprland. 
-- Asi que revisalos antes de pulsar teclas y cambialos a tu gusto.

-- @1337ernst  󰻞 : Apps.
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("nvim ~/.config/hypr/hyprland.lua"))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("~/.config/wofi/scripts/wofi-smart.sh"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("bemoji"))


-- @1337ernst  󰻞 : Window management.
-- Gestion de ventanas.
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- @1337ernst  󰻞 : Zoom.
hl.bind(mainMod .. " + ALT + mouse_down", function() set_zoom(zoom * 1.5) end)
hl.bind(mainMod .. " + ALT + mouse_up", function() set_zoom(zoom / 1.5) end)
hl.bind(mainMod .. " + ALT + 0", function() set_zoom(1.0) end)

-- @1337ernst  󰻞 : Screenshot. D = full screen, S = Drag to select a region
-- Capturas de pantalla. D = pantalla completa, S = arrastra, selecciona y suelta.
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("grim ~/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("~/dev/config/dotfiles/hypr/scripts/screenshot.sh"))


-- @1337ernst  󰻞 : Escape fix, some windows (like the GTK audio volume control)
-- ignore the escape key, so this bind runs a handler script to make it work everywhere.
-- Arreglo del escape, algunas ventanas (como el control de volumen de GTK)
-- no respondian a la tecla escape, asi que este bind ejecuta un script
-- para que funcione en todas.
hl.bind("escape", 
hl.dsp.exec_cmd("~/dev/config/dotfiles/waybar/scripts/escape-handler.sh"), { non_consuming = true })

-- @1337ernst  󰻞 : Zen mode hides the bars and everything elsa, leaving only the
-- wallpaper, press escape to exit it.
-- El modo zen oculta las barras y todo lo demas, y deja solo el wallpaper,
-- Pulsa escape para salir.
hl.define_submap("zen", function()
    hl.bind("escape", function()
        hl.exec_cmd("~/dev/config/dotfiles/swaync/scripts/zen-toggle.sh")
        hl.dispatch(hl.dsp.submap("reset"))
    end)
end)

-- @1337ernst  󰻞 : Focus.
-- Enfoque.
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "l" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "r" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "u" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "d" }))

-- @1337ernst  󰻞 : Workspaces.
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = 10 }))

-- @1337ernst  󰻞 : Mouse wheel to switch workspaces (same direction as the conf).
-- Rueda del raton entre el workspaces (mismo sentido que tu conf)
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("CTRL + ALT + N", hl.dsp.exec_cmd("sh -c 'sleep 0.1; wtype ñ'"))
hl.bind("CTRL + ALT + SHIFT + N", hl.dsp.exec_cmd("sh -c 'sleep 0.1; wtype Ñ'"))

-- @1337ernst  󰻞 : Special workspace.
hl.bind(mainMod .. " + W", hl.dsp.window.move({ workspace = "special" }))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.workspace.toggle_special("special"))

-- @1337ernst  󰻞 : Move and resize windows.
-- Mover y cambiar el tamaño de las ventanas.
hl.bind("SUPER + SHIFT + left", hl.dsp.window.swap({ direction = "l" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.swap({ direction = "r" }))
hl.bind("SUPER + SHIFT + up", hl.dsp.window.swap({ direction = "u" }))
hl.bind("SUPER + SHIFT + down", hl.dsp.window.swap({ direction = "d" }))
hl.bind(mainMod .. " + minus", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + plus", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + plus", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { repeating = true })
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- @1337ernst  󰻞 : Media and hardware keys.
-- Teclas de multimedia y hardware.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true, locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeating = true, locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl s 10%+"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), { repeating = true, locked = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
