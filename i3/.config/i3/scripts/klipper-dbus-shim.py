#!/usr/bin/env python3
"""Minimal org.kde.klipper D-Bus shim for i3wm (used by Kiview).

Kiview unconditionally queries org.kde.klipper (/klipper) to back up and
restore clipboard contents even under X11. Outside KDE Plasma, plasmashell
is not running to provide that D-Bus service. This lightweight daemon
exposes org.kde.klipper.klipper backed by xclip when running outside Plasma.
"""

import os
import signal
import subprocess
import sys

import gi

gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

PID_FILE = os.path.expanduser("~/.local/state/klipper-dbus-shim.pid")

INTROSPECTION_XML = """
<node>
  <interface name="org.kde.klipper.klipper">
    <method name="getClipboardContents">
      <arg type="s" direction="out"/>
    </method>
    <method name="setClipboardContents">
      <arg type="s" name="s" direction="in"/>
    </method>
    <method name="clearClipboardContents"/>
  </interface>
</node>
"""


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


def set_clipboard_text(text):
    try:
        if text.startswith("file://"):
            subprocess.run(
                ["xclip", "-i", "-selection", "clipboard", "-t", "text/uri-list"],
                input=text,
                text=True,
                stderr=subprocess.DEVNULL,
                check=False,
            )
        else:
            subprocess.run(
                ["xclip", "-i", "-selection", "clipboard"],
                input=text,
                text=True,
                stderr=subprocess.DEVNULL,
                check=False,
            )
    except OSError:
        pass


def replace_existing():
    os.makedirs(os.path.dirname(PID_FILE), exist_ok=True)
    try:
        with open(PID_FILE, "r", encoding="utf-8") as f:
            old_pid = int(f.read().strip())
        if old_pid != os.getpid():
            os.kill(old_pid, signal.SIGTERM)
    except (OSError, ValueError):
        pass
    with open(PID_FILE, "w", encoding="utf-8") as f:
        f.write(str(os.getpid()))


def on_method_call(
    _conn, _sender, _path, _iface, method_name, parameters, invocation
):
    if method_name == "getClipboardContents":
        invocation.return_value(GLib.Variant("(s)", (get_clipboard_text(),)))
    elif method_name == "setClipboardContents":
        (text,) = parameters.unpack()
        set_clipboard_text(text)
        invocation.return_value(None)
    elif method_name == "clearClipboardContents":
        set_clipboard_text("")
        invocation.return_value(None)
    else:
        invocation.return_dbus_error(
            "org.freedesktop.DBus.Error.UnknownMethod",
            f"Unknown method: {method_name}",
        )


def main():
    replace_existing()
    node_info = Gio.DBusNodeInfo.new_for_xml(INTROSPECTION_XML)
    iface_info = node_info.lookup_interface("org.kde.klipper.klipper")
    loop = GLib.MainLoop()

    def on_bus_acquired(conn, _name):
        conn.register_object("/klipper", iface_info, on_method_call, None, None)

    def on_name_lost(_conn, _name):
        loop.quit()

    Gio.bus_own_name(
        Gio.BusType.SESSION,
        "org.kde.klipper",
        Gio.BusNameOwnerFlags.NONE,
        on_bus_acquired,
        None,
        on_name_lost,
    )
    signal.signal(signal.SIGTERM, lambda *_: loop.quit())
    signal.signal(signal.SIGINT, lambda *_: loop.quit())
    loop.run()


if __name__ == "__main__":
    main()
