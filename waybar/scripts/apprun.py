#!/usr/bin/env python3

#                           ╭────────────────────────────╮
#                           │          APP RUN          │
#                           │       ABRIR APP RUN        │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : Shows the open windows. Waybar mode (--waybar) prints the count and
# a tooltip. Default mode opens a wofi menu with icons where you can kill a window.
# Muestra las ventanas abiertas. El modo waybar (--waybar) imprime el numero y un
# tooltip. El modo normal abre un menu de wofi con iconos para matar una ventana.

# @1337ernst  󰻞 : Needs: hyprctl, wofi, notify-send and python-gobject (GTK 3).
# wtype is optional (moves the cursor).
# Necesita: hyprctl, wofi, notify-send y python-gobject (GTK 3).
# wtype es opcional (mueve el cursor).

import html
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import threading
import time

#                           ╭────────────────────────────╮
#                           │          SETTINGS         │
#                           │           AJUSTES          │
#                           ╰────────────────────────────╯

WOFI_DIR = os.path.expanduser("~/dev/config/dotfiles/wofi")
WOFI_CONF = os.path.join(WOFI_DIR, "apprun-config")
WOFI_STYLE = os.path.join(WOFI_DIR, "apprun.css")
LOG = "/tmp/apprun.log"
ROW_CHARS = 27          # max characters per row so the bubble fits the window

# Window height: the same in every state, so it never jumps when expanding
ROW_PX = 38             # approximate height of one row
OVERHEAD_PX = 36        # margins (the hidden search bar is pulled up by the CSS)
MAX_HEIGHT = 400        # never taller than this
MIN_HEIGHT = 300
EXTRA_ROWS = 2          # fixed Exit row + the expanded action

KEY_DELAY = 0.12        # seconds to wait after wofi appears before sending keys

TERMINALS = {"kitty", "alacritty", "foot", "wezterm", "ghostty",
             "org.wezfurlong.wezterm", "com.mitchellh.ghostty"}

# Nerd Font icons
ICON_KILL = "\uf071"
ICON_EXIT = "\uf08b"

ACTIONS = [
    ("kill", ICON_KILL, "Kill process"),
]
ACTION_BASE = 500       # tags >= this number are actions, below are app
EXIT_TAG = 900          # tag of the fixed Exit row at the top
INDENT = "      "       # indentation of the action under its app

# @1337ernst  󰻞 : Invisible tag (zero-width characters) that identifies each row.
# Tag invisible (caracteres de ancho cero) que identifica cada fila.
ZW = {"0": "\u200b", "1": "\u200c"}
ZW_REV = {v: k for k, v in ZW.items()}
TAG_BITS = 10

#                           ╭────────────────────────────╮
#                           │          HELPERS          │
#                           │         AYUDANTES          │
#                           ╰────────────────────────────╯

def log(message):
    try:
        with open(LOG, "a") as f:
            f.write(message.rstrip() + "\n")
    except OSError:
        pass


# @1337ernst  󰻞 : ensure_hypr_env : Sets the Hyprland instance signature if it is
# missing (waybar can start before Hyprland exports it).
# ensure_hypr_env : Pone la firma de instancia de Hyprland si falta (waybar puede
# iniciar antes de que Hyprland la exporte).
def ensure_hypr_env():
    if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
        return
    runtime = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
    base = os.path.join(runtime, "hypr")
    try:
        dirs = [os.path.join(base, d) for d in os.listdir(base)]
        dirs = [d for d in dirs if os.path.isdir(d)]
        if dirs:
            newest = max(dirs, key=os.path.getmtime)
            os.environ["HYPRLAND_INSTANCE_SIGNATURE"] = os.path.basename(newest)
    except OSError:
        pass


# @1337ernst  󰻞 : tag / untag : Turn a number into ann invisible tag and back.
# tag / untag : Convierten un numero en un tag invisible y de vuelta.
def tag(i):
    return "".join(ZW[b] for b in format(i, f"0{TAG_BITS}b"))


def untag(text):
    bits = "".join(ZW_REV[ch] for ch in text if ch in ZW_REV)
    return int(bits, 2) if len(bits) == TAG_BITS else None


def ws_id(c):
    """Workspace number, tolerant to Hyprland JSON changes."""
    ws = c.get("workspace") or {}
    wid = ws.get("id")
    if isinstance(wid, int):
        return wid
    name = str(ws.get("name", ""))
    if name.startswith("special"):
        return -1
    try:
        return int(name)
    except ValueError:
        return 0


def get_clients():
    result = subprocess.run(["hyprctl", "clients", "-j"],
                            capture_output=True, text=True, timeout=3)
    if result.returncode != 0 or not result.stdout.strip():
        raise RuntimeError(result.stderr.strip() or "hyprctl returned no data")
    clients = [c for c in json.loads(result.stdout)
               if c.get("mapped") and c.get("class")]
    clients.sort(key=lambda c: (ws_id(c), c["class"].lower(), c["address"]))
    return clients


def ws_label(c):
    ws = c.get("workspace") or {}
    name = str(ws.get("name") or ws_id(c))
    return "S" if name.startswith("special") else name


def is_terminal(c):
    return c["class"].lower() in TERMINALS or c["class"].endswith("-popup")


# @1337ernst  󰻞 : proc_info : Finds the deepest child process of a pid and returns
# its command and folder.
# proc_info : Busca el proceso hijo mas profundo de un pid y devuelve su comando y
# su carpeta.
def proc_info(pid):
    try:
        cur = pid
        for _ in range(10):
            with open(f"/proc/{cur}/task/{cur}/children") as f:
                kids = f.read().split()
            if not kids:
                break
            cur = int(kids[-1])
        with open(f"/proc/{cur}/cmdline", "rb") as f:
            cmd = f.read().replace(b"\0", b" ").decode(errors="ignore").strip()
        parts = cmd.split()
        if parts:
            parts[0] = os.path.basename(parts[0]).lstrip("-")
            cmd = " ".join(parts)
        cwd = os.readlink(f"/proc/{cur}/cwd")
        return cmd, os.path.basename(cwd) or cwd
    except (OSError, ValueError):
        return "", ""


def describe(c):
    """What is inside the window: command @ folder for terminals, title otherwise."""
    if is_terminal(c):
        cmd, folder = proc_info(c["pid"])
        if cmd:
            return f"{cmd} @ {folder}"
    return c["title"]


def short(text, n):
    return text if len(text) <= n else text[:n - 1] + "…"


def kill_process(pid):
    """Ask nicely first (SIGTERM), then force (SIGKILL) if still alive."""
    try:
        os.kill(pid, signal.SIGTERM)
        for _ in range(10):
            time.sleep(0.1)
            os.kill(pid, 0)          # raises OSError if the process is gone
        os.kill(pid, signal.SIGKILL)
        return True
    except ProcessLookupError:
        return True                  # already dead, good
    except OSError as e:
        log(f"kill {pid} failed: {e}")
        subprocess.run(["notify-send", "App", f"Could not kill process {pid}: {e}"])
        return False


#                           ╭────────────────────────────╮
#                           │        WAYBAR MODE        │
#                           │        MODO WAYBAR         │
#                           ╰────────────────────────────╯

# @1337ernst  󰻞 : waybar : Prints the JSON for waybar: window count and a tooltip
# with the list. On error it prints "?" so the module does not disappear.
# waybar : Imprime el JSON para waybar: cantidad de ventanas y un tooltip con la
# lista. Si hay error imprime "?" para que el modulo no desaparezca.
def waybar():
    try:
        clients = get_clients()
    except Exception as e:  # never leave the module empty: Waybar would hide it
        log(f"waybar mode failed: {e}")
        print(json.dumps({"text": "?",
                          "tooltip": html.escape(f"hyprctl failed: {e}")}), flush=True)
        return
    lines = [f"[{ws_label(c)}] {html.escape(c['class'])} - {html.escape(describe(c))}"
             for c in clients]
    print(json.dumps({
        "text": f"{len(clients)}",
        "tooltip": "\n".join(lines) if lines else "No open app",
    }), flush=True)


#                           ╭────────────────────────────╮
#                           │         MENU MODE         │
#                           │          MODO MENU         │
#                           ╰────────────────────────────╯

def icon_path(theme, name):
    for n in (name, name.lower(), name.split(".")[-1].lower()):
        info = theme.lookup_icon(n, 32, 0)
        if info:
            return info.get_filename()
    info = theme.lookup_icon("application-x-executable", 32, 0)
    return info.get_filename() if info else ""


def wofi_open():
    """Wait until the wofi surface exists (up to ~1.5 s)."""
    end = time.time() + 1.5
    while time.time() < end:
        out = subprocess.run(["hyprctl", "layers", "-j"],
                             capture_output=True, text=True).stdout
        if re.search(r'"namespace":\s*"wofi"', out):
            return True
        time.sleep(0.02)
    return False


# @1337ernst  󰻞 : move_cursor : Presses Down n times so the cursor lands on the row
# we want.
# move_cursor : Presiona Down n veces para que el cursor caiga en la fila que
# queremos.
def move_cursor(n):
    if n <= 0 or not shutil.which("wtype"):
        return
    if not wofi_open():
        return
    time.sleep(KEY_DELAY)
    subprocess.run(["wtype", "-d", "5"] + ["-k", "Down"] * n)


# @1337ernst  󰻞 : pick : Opens wofi with the rows and returns what was chosen.
# pick : Abre wofi con las filas y devuelve lo que se eligio.
def pick(lines, height, down=0):
    cmd = ["wofi", "--conf", WOFI_CONF, "--style", WOFI_STYLE,
           "--dmenu", "--cache-file=/dev/null", "--height", str(height)]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE, text=True)
    if down:
        threading.Thread(target=move_cursor, args=(down,), daemon=True).start()
    out, err = proc.communicate("\n".join(lines))
    if err.strip():
        log(err)
    out = out.strip()
    if ":text:" in out:                      # in case wofi returns the img: prefix
        out = out.split(":text:", 1)[1].strip()
    return out


# @1337ernst  󰻞 : menu : Main loop. Shows the windows, click one to expand it and
# pick Kill process. Esc or Exit closes the menu.
# menu : Bucle principal. Muestra las ventanas, haz click en una para expandirla y
# elige Kill process. Esc o Exit cierra el menu.
def menu():
    # GTK is only needed here, so Waybar mode starts fast
    import gi
    gi.require_version("Gtk", "3.0")
    from gi.repository import Gtk

    theme = Gtk.IconTheme.get_default()
    expanded = None                           # address of the app with the action open
    keep_addr = None                          # app that keeps the cursor
    keep_pos = None                           # row position that keeps the cursor
    while True:
        try:
            clients = get_clients()
        except Exception as e:
            log(f"menu failed: {e}")
            subprocess.run(["notify-send", "App", f"hyprctl failed: {e}"])
            return
        if not clients:
            subprocess.run(["notify-send", "App", "No open app"])
            return
        by_addr = {c["address"]: c for c in clients}
        if expanded not in by_addr:
            expanded = None

        height = max(MIN_HEIGHT,
             min(MAX_HEIGHT,
                 OVERHEAD_PX + (len(clients) + EXTRA_ROWS) * ROW_PX))

        rows = [f"{ICON_EXIT}  Exit{tag(EXIT_TAG)}"]   # fixed row at the top
        pos = {}                                        # app address -> row position
        for i, c in enumerate(clients):
            pos[c["address"]] = len(rows)
            label = short(f"{ws_label(c)} | {describe(c)}", ROW_CHARS) + tag(i)
            rows.append(f"img:{icon_path(theme, c['class'])}:text:{label}")
            if c["address"] == expanded:      # action right below the app
                for k, (_, icon, text) in enumerate(ACTIONS):
                    rows.append(f"{INDENT}{icon}  {text}{tag(ACTION_BASE + k)}")

        # where the cursor should be when wofi opens
        if keep_addr in pos:
            down = pos[keep_addr]
        elif keep_pos is not None:
            down = min(keep_pos, len(rows) - 1)
        else:
            down = 0

        n = untag(pick(rows, height, down))
        if n is None or n == EXIT_TAG:
            return                            # Esc or Exit row: leave

        if n >= ACTION_BASE:                  # an action was chosen
            k = n - ACTION_BASE
            if expanded is None or k >= len(ACTIONS):
                return
            target = by_addr.get(expanded)
            if target:
                kill_process(target["pid"])
            time.sleep(0.25)                  # let Hyprland update the list
            keep_addr = None
            keep_pos = pos.get(expanded)      # same position: the next app takes it
            expanded = None
            continue

        if not 0 <= n < len(clients):
            return
        address = clients[n]["address"]       # click on an app: expand / collapse
        expanded = None if expanded == address else address
        keep_addr = address                   # cursor stays on the clicked app
        keep_pos = None


#                           ╭────────────────────────────╮
#                           │           MAIN            │
#                           │         PRINCIPAL          │
#                           ╰────────────────────────────╯

if __name__ == "__main__":
    ensure_hypr_env()
    if "--waybar" in sys.argv:
        waybar()
    else:
        menu()
