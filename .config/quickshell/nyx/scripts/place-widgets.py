#!/usr/bin/env python3
"""Position all widget windows from their saved config."""
import sys
from Xlib import display

config_path = sys.argv[1]
primary_x = int(sys.argv[2]) if len(sys.argv) > 2 else 0

positions = {}
try:
    with open(config_path, "r", encoding="utf-8") as handle:
        for line in handle:
            parts = line.split("=")
            if len(parts) != 2:
                continue
            fields = parts[1].strip().split(",")
            if len(fields) >= 3:
                positions[parts[0]] = (int(fields[1]), int(fields[2]))
except Exception:
    pass

d = display.Display()
root = d.screen().root
net_name = d.intern_atom("_NET_WM_NAME")
utf8 = d.intern_atom("UTF8_STRING")

found = {}
for child in root.query_tree().children:
    try:
        prop = child.get_full_property(net_name, utf8)
        name = prop.value.decode("utf-8", "replace") if prop else ""
        if name.startswith("nyx-widget-"):
            found[name[len("nyx-widget-"):]] = child
    except Exception:
        continue

for name, window in found.items():
    if name in positions:
        x, y = positions[name]
        window.configure(x=primary_x + x, y=y)

d.sync()
