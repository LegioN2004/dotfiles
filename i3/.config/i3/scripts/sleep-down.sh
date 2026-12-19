#!/usr/bin/env bash
set -euo pipefail

# Turn off Bluetooth
if command -v bluetoothctl >/dev/null 2>&1; then
  bluetoothctl power off >/dev/null 2>&1 || true
fi
if command -v rfkill >/dev/null 2>&1; then
  rfkill block bluetooth >/dev/null 2>&1 || true
fi

# Close all GUI windows in i3 except terminal (kitty / ttrm scratchpad)
if command -v i3-msg >/dev/null 2>&1 && command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY'
import json
import subprocess

KEEP_CLASSES = {"kitty", "ttrm"}

tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"], text=True))
con_ids = []

def walk(node):
    if node.get("window") is not None:
        props = node.get("window_properties") or {}
        cls = (props.get("class") or "").lower()
        if cls not in KEEP_CLASSES:
            con_ids.append(node["id"])
    for key in ("nodes", "floating_nodes"):
        for child in node.get(key) or []:
            walk(child)

walk(tree)
for cid in con_ids:
    subprocess.run(["i3-msg", f"[con_id={cid}]", "kill"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
PY
fi

sleep 0.8
exec systemctl suspend
