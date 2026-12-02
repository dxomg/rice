#!/usr/bin/env python3
"""Write the X11 pointer position to a file until the left button is released."""
import sys
import time
from Xlib import display, X

path = sys.argv[1]
d = display.Display()
root = d.screen().root

while True:
    pointer = root.query_pointer()
    if not (pointer.mask & X.Button1Mask):
        break
    with open(path, "w", encoding="utf-8") as handle:
        handle.write(f"{pointer.root_x} {pointer.root_y}\n")
    time.sleep(0.015)

with open(path, "w", encoding="utf-8") as handle:
    handle.write("done\n")
