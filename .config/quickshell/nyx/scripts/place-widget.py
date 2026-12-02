#!/usr/bin/env python3
"""Move a widget window by its name using X11 directly."""
import sys
from Xlib import display

if len(sys.argv) != 4:
    sys.exit(1)

name = "nyx-widget-" + sys.argv[1]
x, y = int(sys.argv[2]), int(sys.argv[3])

d = display.Display()
root = d.screen().root
net_name = d.intern_atom("_NET_WM_NAME")
utf8 = d.intern_atom("UTF8_STRING")

for child in root.query_tree().children:
    try:
        prop = child.get_full_property(net_name, utf8)
        current = prop.value.decode("utf-8", "replace") if prop else ""
        if current == name:
            child.configure(x=x, y=y)
            d.sync()
            break
    except Exception:
        continue
