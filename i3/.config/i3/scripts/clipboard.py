#!/usr/bin/env python3
"""Lightweight KDE-compatible clipboard history & Rofi picker for i3wm.

Reads KDE Klipper's SQLite history (~/.local/share/klipper/history3.sqlite) in
read-only mode alongside i3-session copies stored in ~/.local/state/i3-clipboard.json,
so clipboard history works seamlessly in i3wm via Super+V (matching KDE's Meta+V).
"""

import json
import os
import sqlite3
import subprocess
import sys
import time

STATE_FILE = os.path.expanduser("~/.local/state/i3-clipboard.json")
KLIPPER_DB = os.path.expanduser("~/.local/share/klipper/history3.sqlite")
MAX_ITEMS = 60


def load_state():
    try:
        with open(STATE_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
            if isinstance(data, list):
                return data
    except (OSError, json.JSONDecodeError):
        pass
    return []


def save_state(items):
    os.makedirs(os.path.dirname(STATE_FILE), exist_ok=True)
    with open(STATE_FILE, "w", encoding="utf-8") as f:
        json.dump(items[:MAX_ITEMS], f)


def read_klipper_items():
    if not os.path.exists(KLIPPER_DB):
        return []
    try:
        conn = sqlite3.connect(f"file:{KLIPPER_DB}?mode=ro", uri=True)
        rows = conn.execute(
            "SELECT text FROM main WHERE text IS NOT NULL AND text != '' "
            "ORDER BY COALESCE(last_used_time, added_time) DESC LIMIT ?",
            (MAX_ITEMS,),
        ).fetchall()
        conn.close()
        return [r[0] for r in rows if isinstance(r[0], str) and r[0].strip()]
    except sqlite3.Error:
        return []


def get_clipboard():
    try:
        return subprocess.check_output(
            ["xclip", "-o", "-selection", "clipboard"],
            stderr=subprocess.DEVNULL,
            text=True,
        )
    except (OSError, subprocess.SubprocessError):
        return ""


def set_clipboard(text):
    for sel in ("clipboard", "primary"):
        try:
            subprocess.run(
                ["xclip", "-i", "-selection", sel],
                input=text,
                text=True,
                stderr=subprocess.DEVNULL,
                check=False,
            )
        except OSError:
            pass


def watch_loop():
    last = ""
    while True:
        cur = get_clipboard()
        if cur and cur != last and cur.strip():
            last = cur
            items = load_state()
            items = [x for x in items if x != cur]
            items.insert(0, cur)
            save_state(items)
        time.sleep(0.8)


def show_menu():
    seen = set()
    combined = []
    for item in load_state() + read_klipper_items():
        if item not in seen and item.strip():
            seen.add(item)
            combined.append(item)

    if not combined:
        subprocess.run(["notify-send", "Clipboard", "History is empty"], check=False)
        return

    # Escape newlines for single-line Rofi display while keeping raw item index
    display_lines = []
    for idx, item in enumerate(combined[:MAX_ITEMS]):
        preview = item.replace("\r", "").replace("\n", " ⏎ ")
        if len(preview) > 120:
            preview = preview[:117] + "..."
        display_lines.append(f"{idx}: {preview}")

    res = subprocess.run(
        ["rofi", "-dmenu", "-i", "-p", "Clipboard", "-format", "i"],
        input="\n".join(display_lines),
        text=True,
        capture_output=True,
        check=False,
    )
    if res.returncode == 0 and res.stdout.strip().isdigit():
        idx = int(res.stdout.strip())
        if 0 <= idx < len(combined):
            chosen = combined[idx]
            set_clipboard(chosen)
            items = load_state()
            items = [x for x in items if x != chosen]
            items.insert(0, chosen)
            save_state(items)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "watch":
        watch_loop()
    else:
        show_menu()
