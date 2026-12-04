#!/usr/bin/env python3
"""Zero-dependency native i3bar JSON status generator (Catppuccin Mocha pills)."""

import json
import os
import select
import shutil
import subprocess
import sys
import time
from datetime import datetime

BG = "#1e1e2e"
TRANS = "#00000000"
TEXT = "#cdd6f4"
BLUE = "#89b4fa"
MAUVE = "#cba6f7"
GREEN = "#a6e3a1"
YELLOW = "#f9e2af"
PEACH = "#fab387"
RED = "#f38ba8"
TEAL = "#94e2d5"

CAP_L = "\ue0b6"
CAP_R = "\ue0b4"

SHOW_NET_IP = False
SHOW_MEM_GIB = False
PREV_CPU = None


def read_text(path, default=""):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return f.read().strip()
    except OSError:
        return default


def run_cmd(cmd):
    try:
        return subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True).strip()
    except (OSError, subprocess.SubprocessError):
        return ""


def get_net():
    if shutil.which("nmcli"):
        out = run_cmd(["nmcli", "-t", "-f", "ACTIVE,TYPE,DEVICE,NAME", "con", "show", "--active"])
        for line in out.splitlines():
            parts = line.split(":")
            if len(parts) >= 4 and parts[0] == "yes":
                ctype, dev, name = parts[1], parts[2], parts[3]
                icon = "󰤨" if "wireless" in ctype or "wifi" in ctype else "󰈀"
                if SHOW_NET_IP:
                    ip = run_cmd(["sh", "-c", f"ip -4 -o addr show dev {dev} | awk '{{print $4}}' | cut -d/ -f1 | head -n1"])
                    return f"{icon} {ip or name}", BLUE
                return f"{icon} {name}", BLUE
    return "󰤭 offline", RED


def get_cpu():
    global PREV_CPU
    line = read_text("/proc/stat").splitlines()[0] if read_text("/proc/stat") else ""
    if not line.startswith("cpu "):
        return "󰍛 --%", TEXT
    vals = [int(x) for x in line.split()[1:]]
    idle = vals[3] + (vals[4] if len(vals) > 4 else 0)
    total = sum(vals)
    pct = 0.0
    if PREV_CPU is not None:
        dt = total - PREV_CPU[0]
        di = idle - PREV_CPU[1]
        if dt > 0:
            pct = 100.0 * (dt - di) / dt
    PREV_CPU = (total, idle)
    color = RED if pct >= 85 else (YELLOW if pct >= 60 else GREEN)
    return f"󰍛 {pct:2.0f}%", color


def get_mem():
    info = {}
    for line in read_text("/proc/meminfo").splitlines():
        if ":" in line:
            k, v = line.split(":", 1)
            info[k] = int(v.strip().split()[0])
    total = info.get("MemTotal", 0)
    avail = info.get("MemAvailable", 0)
    if total <= 0:
        return "󰘚 --", TEAL
    used = total - avail
    if SHOW_MEM_GIB:
        return f"󰘚 {used / 1048576:.1f}/{total / 1048576:.1f}G", TEAL
    pct = 100.0 * used / total
    color = RED if pct >= 85 else (YELLOW if pct >= 70 else TEAL)
    return f"󰘚 {pct:2.0f}%", color


def get_temp():
    temps = []
    base = "/sys/class/thermal"
    if os.path.isdir(base):
        for entry in os.listdir(base):
            if entry.startswith("thermal_zone"):
                val = read_text(os.path.join(base, entry, "temp"))
                if val.isdigit():
                    temps.append(int(val) / 1000.0)
    if not temps:
        return "󰔏 --°C", PEACH
    t = max(temps)
    color = RED if t >= 80 else (YELLOW if t >= 68 else PEACH)
    return f"󰔏 {t:.0f}°C", color


def get_backlight():
    bl = "/sys/class/backlight/amdgpu_bl1"
    if not os.path.isdir(bl):
        for d in os.listdir("/sys/class/backlight") if os.path.isdir("/sys/class/backlight") else []:
            bl = os.path.join("/sys/class/backlight", d)
            break
    cur = read_text(os.path.join(bl, "actual_brightness")) or read_text(os.path.join(bl, "brightness"))
    mx = read_text(os.path.join(bl, "max_brightness"))
    if cur.isdigit() and mx.isdigit() and int(mx) > 0:
        pct = round(100 * int(cur) / int(mx))
        return f"󰃠 {pct}%", YELLOW
    return "󰃠 --%", YELLOW


def get_sound():
    if shutil.which("wpctl"):
        out = run_cmd(["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"])
        if "Volume:" in out:
            muted = "[MUTED]" in out
            try:
                vol = round(float(out.split()[1]) * 100)
            except (IndexError, ValueError):
                vol = 0
            if muted:
                return "󰖁 muted", RED
            icon = "󰕾" if vol >= 50 else ("󰖀" if vol > 0 else "󰕿")
            return f"{icon} {vol}%", MAUVE
    return "󰕾 --", MAUVE


def get_battery():
    bat = "/sys/class/power_supply/BAT0"
    cap = read_text(os.path.join(bat, "capacity"))
    status = read_text(os.path.join(bat, "status"))
    if not cap.isdigit():
        return "󰂄 AC", GREEN
    pct = int(cap)
    if status == "Charging":
        return f"󰂄 {pct}%", GREEN
    if status == "Full":
        return f"󰁹 {pct}%", GREEN
    icons = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
    icon = icons[min(10, max(0, pct // 10))]
    color = RED if pct <= 15 else (YELLOW if pct <= 30 else GREEN)
    return f"{icon} {pct}%", color


def pill(name, text, fg):
    return [
        {"name": name, "full_text": CAP_L, "color": BG, "background": TRANS, "separator": False, "separator_block_width": 0},
        {"name": name, "full_text": f" {text} ", "color": fg, "background": BG, "separator": False, "separator_block_width": 0},
        {"name": name, "full_text": CAP_R, "color": BG, "background": TRANS, "separator": False, "separator_block_width": 6},
    ]


def build_bar():
    blocks = []
    for name, fn in [
        ("net", get_net),
        ("cpu", get_cpu),
        ("mem", get_mem),
        ("temp", get_temp),
        ("backlight", get_backlight),
        ("sound", get_sound),
        ("battery", get_battery),
    ]:
        txt, fg = fn()
        blocks.extend(pill(name, txt, fg))
    now = datetime.now().strftime("󰸗 %a %d %b %H:%M")
    blocks.extend(pill("time", now, TEXT))
    return blocks


def handle_click(line):
    global SHOW_NET_IP, SHOW_MEM_GIB
    line = line.strip().lstrip(",")
    if not line.startswith("{"):
        return
    try:
        ev = json.loads(line)
    except json.JSONDecodeError:
        return
    name = ev.get("name")
    btn = ev.get("button")
    if name == "net" and btn == 1:
        SHOW_NET_IP = not SHOW_NET_IP
    elif name == "mem" and btn == 1:
        SHOW_MEM_GIB = not SHOW_MEM_GIB
    elif name == "backlight":
        if btn == 4:
            subprocess.Popen(["brightnessctl", "set", "+5%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        elif btn == 5:
            subprocess.Popen(["brightnessctl", "set", "5%-"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elif name == "sound":
        if btn == 1:
            subprocess.Popen(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        elif btn == 3:
            subprocess.Popen(["pavucontrol"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        elif btn == 4:
            subprocess.Popen(["pactl", "set-sink-volume", "@DEFAULT_SINK@", "+5%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        elif btn == 5:
            subprocess.Popen(["pactl", "set-sink-volume", "@DEFAULT_SINK@", "-5%"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    print(json.dumps({"version": 1, "click_events": True}), flush=True)
    print("[", flush=True)
    # Prime CPU baseline
    get_cpu()
    time.sleep(0.1)
    while True:
        print(json.dumps(build_bar()) + ",", flush=True)
        deadline = time.monotonic() + 2.0
        while True:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                break
            r, _, _ = select.select([sys.stdin], [], [], remaining)
            if r:
                line = sys.stdin.readline()
                if not line:
                    return
                handle_click(line)
                break


if __name__ == "__main__":
    main()
