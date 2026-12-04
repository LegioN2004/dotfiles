#!/usr/bin/env python3
"""KDE-compatible clipboard history (text + images) & Rofi picker for i3wm.

Tracks X11 clipboard text and PNG images in ~/.local/state/i3-clipboard/
and merges KDE Klipper's SQLite history (~/.local/share/klipper/history3.sqlite)
in read-only mode. Supports deleting individual entries (Del) or clearing
history (Shift+Del). Bound to Super+V in i3wm.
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
IGNORED_FILE = os.path.join(STATE_DIR, "ignored.json")
IMAGES_DIR = os.path.join(STATE_DIR, "images")
PID_FILE = os.path.join(STATE_DIR, "watch.pid")
KLIPPER_DB = os.path.expanduser("~/.local/share/klipper/history3.sqlite")
MAX_ITEMS = 60


def ensure_dirs():
    os.makedirs(IMAGES_DIR, exist_ok=True)


def entry_key(entry):
    if entry.get("type") == "image":
        return f"image:{entry.get('path', '')}"
    return f"text:{entry.get('text', '')}"


def load_json_list(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
            if isinstance(data, list):
                return data
    except (OSError, json.JSONDecodeError):
        pass
    return []


def load_state():
    return [
        x for x in load_json_list(STATE_FILE)
        if isinstance(x, dict) and x.get("type") in ("text", "image")
    ]


def save_state(items):
    ensure_dirs()
    kept = items[:MAX_ITEMS]
    with open(STATE_FILE, "w", encoding="utf-8") as f:
        json.dump(kept, f)
    active_paths = {x["path"] for x in kept if x.get("type") == "image"}
    try:
        for name in os.listdir(IMAGES_DIR):
            p = os.path.join(IMAGES_DIR, name)
            if p not in active_paths:
                os.remove(p)
    except OSError:
        pass


def load_ignored():
    return set(load_json_list(IGNORED_FILE))


def save_ignored(keys):
    ensure_dirs()
    with open(IGNORED_FILE, "w", encoding="utf-8") as f:
        json.dump(list(keys)[-200:], f)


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


def clear_x11_clipboard():
    for sel in ("clipboard", "primary"):
        try:
            subprocess.run(
                ["xclip", "-i", "-selection", sel],
                input=b"",
                stderr=subprocess.DEVNULL,
                check=False,
            )
        except OSError:
            pass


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


def prepend_entry(entry):
    key = entry_key(entry)
    ignored = load_ignored()
    if key in ignored:
        ignored.discard(key)
        save_ignored(ignored)
    items = [x for x in load_state() if entry_key(x) != key]
    items.insert(0, entry)
    save_state(items)


def delete_entry(entry):
    key = entry_key(entry)
    items = [x for x in load_state() if entry_key(x) != key]
    save_state(items)
    ignored = load_ignored()
    ignored.add(key)
    save_ignored(ignored)
    # If deleted item is currently in X11 clipboard, clear it so watcher won't re-add it
    if entry.get("type") == "image":
        if "image/png" in get_clipboard_targets():
            img = get_clipboard_image()
            if img and os.path.join(IMAGES_DIR, f"{hashlib.sha256(img).hexdigest()[:16]}.png") == entry.get("path"):
                clear_x11_clipboard()
    else:
        if get_clipboard_text() == entry.get("text"):
            clear_x11_clipboard()


def clear_all_entries(combined):
    ignored = load_ignored()
    for item in combined:
        ignored.add(entry_key(item))
    save_ignored(ignored)
    save_state([])
    clear_x11_clipboard()


def capture_current_clipboard(last_sig=None):
    ensure_dirs()
    targets = get_clipboard_targets()
    if "image/png" in targets:
        img = get_clipboard_image()
        if img:
            digest = hashlib.sha256(img).hexdigest()
            sig = ("image", digest)
            if sig != last_sig:
                img_path = os.path.join(IMAGES_DIR, f"{digest[:16]}.png")
                with open(img_path, "wb") as f:
                    f.write(img)
                prepend_entry({"type": "image", "path": img_path, "size": len(img)})
            return sig
    else:
        cur = get_clipboard_text()
        if cur and cur.strip():
            sig = ("text", cur)
            if sig != last_sig:
                prepend_entry({"type": "text", "text": cur})
            return sig
    return last_sig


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
        last_sig = capture_current_clipboard(last_sig)
        time.sleep(0.5)


def build_combined_entries():
    ignored = load_ignored()
    seen = set()
    combined = []
    for item in load_state() + read_klipper_items():
        key = entry_key(item)
        if key in ignored or key in seen:
            continue
        if item["type"] == "image":
            p = item.get("path", "")
            if p and os.path.exists(p):
                seen.add(key)
                combined.append(item)
        else:
            t = item.get("text", "")
            if t and t.strip():
                seen.add(key)
                combined.append(item)
    return combined


def show_menu():
    capture_current_clipboard()
    selected_row = 0

    while True:
        combined = build_combined_entries()
        if not combined:
            subprocess.run(["notify-send", "Clipboard", "History is empty"], check=False)
            return

        selected_row = min(selected_row, len(combined) - 1)
        rofi_rows = []
        for item in combined[:MAX_ITEMS]:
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
                "-mesg",
                "Enter: Copy  |  Del: Delete item  |  Shift+Del: Clear all",
                "-format",
                "i",
                "-selected-row",
                str(selected_row),
                "-kb-remove-char-forward",
                "Control+d",
                "-kb-custom-1",
                "Delete",
                "-kb-custom-2",
                "Shift+Delete",
                "-theme-str",
                "window { width: 48%; } textbox { padding: 6 12; text-color: #a6adc8; } element { padding: 8 10; spacing: 10; } element-icon { size: 44; }",
            ],
            input="\n".join(rofi_rows),
            text=True,
            capture_output=True,
            check=False,
        )

        out_idx = int(res.stdout.strip()) if res.stdout.strip().isdigit() else -1
        if res.returncode == 0 and 0 <= out_idx < len(combined):
            chosen = combined[out_idx]
            set_clipboard(chosen)
            prepend_entry(chosen)
            return
        if res.returncode == 10 and 0 <= out_idx < len(combined):
            delete_entry(combined[out_idx])
            selected_row = out_idx
            continue
        if res.returncode == 11:
            clear_all_entries(combined)
            subprocess.run(["notify-send", "Clipboard", "Cleared clipboard history"], check=False)
            return
        return


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "watch":
        watch_loop()
    else:
        show_menu()
