#!/usr/bin/env python3
"""KDE-compatible clipboard history (text + images) & Rofi picker for i3wm.

Tracks X11 clipboard text and PNG images in ~/.local/state/i3-clipboard/
and merges KDE Klipper's SQLite history (~/.local/share/klipper/history3.sqlite)
in read-only mode. Bound to Super+V in i3wm.
"""

import hashlib
import json
import os
import signal
import sqlite3
import subprocess
import sys
import time

STATE_DIR = os.path.expanduser("~/.local/state/i3-clipboard")
STATE_FILE = os.path.join(STATE_DIR, "history.json")
IMAGES_DIR = os.path.join(STATE_DIR, "images")
PID_FILE = os.path.join(STATE_DIR, "watch.pid")
KLIPPER_DB = os.path.expanduser("~/.local/share/klipper/history3.sqlite")
MAX_ITEMS = 60


def ensure_dirs():
    os.makedirs(IMAGES_DIR, exist_ok=True)


def load_state():
    try:
        with open(STATE_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
            if isinstance(data, list):
                return [
                    x for x in data
                    if isinstance(x, dict) and x.get("type") in ("text", "image")
                ]
    except (OSError, json.JSONDecodeError):
        pass
    return []


def save_state(items):
    ensure_dirs()
    kept = items[:MAX_ITEMS]
    with open(STATE_FILE, "w", encoding="utf-8") as f:
        json.dump(kept, f)
    # Prune unreferenced image files
    active_paths = {x["path"] for x in kept if x.get("type") == "image"}
    try:
        for name in os.listdir(IMAGES_DIR):
            p = os.path.join(IMAGES_DIR, name)
            if p not in active_paths:
                os.remove(p)
    except OSError:
        pass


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
        return [
            {"type": "text", "text": r[0]}
            for r in rows
            if isinstance(r[0], str) and r[0].strip()
        ]
    except sqlite3.Error:
        return []


def get_clipboard_targets():
    try:
        out = subprocess.check_output(
            ["xclip", "-selection", "clipboard", "-t", "TARGETS", "-o"],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1,
        )
        return set(out.splitlines())
    except (OSError, subprocess.SubprocessError):
        return set()


def get_clipboard_image():
    try:
        return subprocess.check_output(
            ["xclip", "-selection", "clipboard", "-t", "image/png", "-o"],
            stderr=subprocess.DEVNULL,
            timeout=2,
        )
    except (OSError, subprocess.SubprocessError):
        return b""


def get_clipboard_text():
    try:
        return subprocess.check_output(
            ["xclip", "-o", "-selection", "clipboard"],
            stderr=subprocess.DEVNULL,
            text=True,
            timeout=1,
        )
    except (OSError, subprocess.SubprocessError):
        return ""


def set_clipboard(entry):
    if entry["type"] == "image":
        path = entry.get("path", "")
        if not os.path.exists(path):
            return
        try:
            with open(path, "rb") as f:
                data = f.read()
            subprocess.run(
                ["xclip", "-i", "-selection", "clipboard", "-t", "image/png"],
                input=data,
                stderr=subprocess.DEVNULL,
                check=False,
            )
        except OSError:
            pass
    else:
        text = entry.get("text", "")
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


def replace_existing_watcher():
    ensure_dirs()
    try:
        with open(PID_FILE, "r", encoding="utf-8") as f:
            old_pid = int(f.read().strip())
        if old_pid != os.getpid():
            os.kill(old_pid, signal.SIGTERM)
            time.sleep(0.1)
    except (OSError, ValueError):
        pass
    with open(PID_FILE, "w", encoding="utf-8") as f:
        f.write(str(os.getpid()))


def watch_loop():
    replace_existing_watcher()
    last_sig = None
    while True:
        targets = get_clipboard_targets()
        if "image/png" in targets:
            img = get_clipboard_image()
            if img:
                digest = hashlib.sha256(img).hexdigest()
                sig = ("image", digest)
                if sig != last_sig:
                    last_sig = sig
                    img_path = os.path.join(IMAGES_DIR, f"{digest[:16]}.png")
                    with open(img_path, "wb") as f:
                        f.write(img)
                    entry = {"type": "image", "path": img_path, "size": len(img)}
                    items = [
                        x for x in load_state()
                        if not (x.get("type") == "image" and x.get("path") == img_path)
                    ]
                    items.insert(0, entry)
                    save_state(items)
        else:
            cur = get_clipboard_text()
            if cur and cur.strip():
                sig = ("text", cur)
                if sig != last_sig:
                    last_sig = sig
                    entry = {"type": "text", "text": cur}
                    items = [
                        x for x in load_state()
                        if not (x.get("type") == "text" and x.get("text") == cur)
                    ]
                    items.insert(0, entry)
                    save_state(items)
        time.sleep(0.5)


def show_menu():
    seen_text = set()
    seen_img = set()
    combined = []
    for item in load_state() + read_klipper_items():
        if item["type"] == "image":
            p = item.get("path", "")
            if p and os.path.exists(p) and p not in seen_img:
                seen_img.add(p)
                combined.append(item)
        else:
            t = item.get("text", "")
            if t and t.strip() and t not in seen_text:
                seen_text.add(t)
                combined.append(item)

    if not combined:
        subprocess.run(["notify-send", "Clipboard", "History is empty"], check=False)
        return

    rofi_rows = []
    for idx, item in enumerate(combined[:MAX_ITEMS]):
        if item["type"] == "image":
            kb = max(1, item.get("size", os.path.getsize(item["path"])) // 1024)
            rofi_rows.append(f"Image ({kb} KB)\0icon\x1f{item['path']}")
        else:
            preview = item["text"].replace("\r", "").replace("\n", " ⏎ ")
            if len(preview) > 110:
                preview = preview[:107] + "..."
            rofi_rows.append(f"{preview}\0icon\x1ftext-x-generic")

    res = subprocess.run(
        [
            "rofi",
            "-dmenu",
            "-i",
            "-show-icons",
            "-p",
            "Clipboard:",
            "-format",
            "i",
            "-theme-str",
            "window { width: 45%; } element-icon { size: 42; }",
        ],
        input="\n".join(rofi_rows),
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
            if chosen["type"] == "image":
                items = [
                    x for x in items
                    if not (x.get("type") == "image" and x.get("path") == chosen["path"])
                ]
            else:
                items = [
                    x for x in items
                    if not (x.get("type") == "text" and x.get("text") == chosen["text"])
                ]
            items.insert(0, chosen)
            save_state(items)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "watch":
        watch_loop()
    else:
        show_menu()
