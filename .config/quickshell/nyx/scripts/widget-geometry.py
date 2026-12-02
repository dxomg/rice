#!/usr/bin/env python3
"""Print widget window geometry relative to the primary monitor."""
import sys
from Xlib import display

primary_x = int(sys.argv[1]) if len(sys.argv) > 1 else 0
d = display.Display()
root = d.screen().root
net_name = d.intern_atom("_NET_WM_NAME")
utf8 = d.intern_atom("UTF8_STRING")

for child in root.query_tree().children:
    try:
        prop = child.get_full_property(net_name, utf8)
        name = prop.value.decode("utf-8", "replace") if prop else ""
        if not name.startswith("nyx-widget-"):
            continue
        geom = child.get_geometry()
        print(name[len("nyx-widget-"):], geom.x - primary_x, geom.y, geom.width, geom.height)
    except Exception:
        continue
