#!/usr/bin/env python3
from openrazer.client import DeviceManager
import subprocess
import sys
import json

ICON = "󰍽"  # rayo + mouse

def get_devices():
    try:
        dm = DeviceManager()
    except Exception:
        return None
    return [d for d in dm.devices if d.has("battery")]

def notify():
    devices = get_devices()
    if devices is None:
        subprocess.run(["notify-send", "Razer Battery", "OpenRazer daemon no disponible", "-u", "critical"])
        return
    if not devices:
        subprocess.run(["notify-send", "Razer Battery", "Sin dispositivos con batería"])
        return
    lines = []
    for d in devices:
        charging = " ⚡ cargando" if d.is_charging else ""
        lines.append(f"{d.name}: {d.battery_level}%{charging}")
    subprocess.run(["notify-send", "Razer Battery", "\n".join(lines)])

def waybar_output():
    devices = get_devices()

    if devices is None:
        print(json.dumps({"text": f"{ICON} --", "tooltip": "OpenRazer daemon no disponible"}))
        return

    if not devices:
        print(json.dumps({"text": f"{ICON} --", "tooltip": "Sin dispositivos Razer con batería"}))
        return

    min_level = min(d.battery_level for d in devices)

    tooltip_lines = []
    for d in devices:
        charging = " ⚡" if d.is_charging else ""
        tooltip_lines.append(f"{d.name}: {d.battery_level}%{charging}")

    print(json.dumps({
        "text": f"{ICON} {min_level}%",
        "tooltip": "\n".join(tooltip_lines)
    }))

if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "notify":
        notify()
    else:
        waybar_output()
