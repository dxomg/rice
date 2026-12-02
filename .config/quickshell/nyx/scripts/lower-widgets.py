#!/usr/bin/env python3
"""Keep Quickshell desktop widgets below normal windows on X11."""
import sys
from Xlib import display, X, Xatom

DEFAULT_SIZES = {(220, 110), (260, 110)}

sizes = set(DEFAULT_SIZES)
if len(sys.argv) > 1:
    try:
        with open(sys.argv[1], "r", encoding="utf-8") as handle:
            for line in handle:
                parts = line.split("=")
                if len(parts) != 2:
                    continue
                fields = parts[1].strip().split(",")
                if len(fields) >= 5:
                    sizes.add((int(fields[3]), int(fields[4])))
    except Exception:
        pass

d = display.Display()
root = d.screen().root
net_name = d.intern_atom("_NET_WM_NAME")
utf8 = d.intern_atom("UTF8_STRING")
net_state = d.intern_atom("_NET_WM_STATE")
below = d.intern_atom("_NET_WM_STATE_BELOW")

for child in root.query_tree().children:
    try:
        geom = child.get_geometry()
        prop = child.get_full_property(net_name, utf8)
        name = prop.value.decode("utf-8", "replace") if prop else ""
    except Exception:
        continue
    if name.startswith("nyx-widget-") or (name == "quickshell" and (geom.width, geom.height) in sizes):
        child.change_property(net_state, Xatom.ATOM, 32, [below])
        child.configure(stack_mode=X.Below)

d.sync()
