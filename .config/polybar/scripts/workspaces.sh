#!/bin/bash
# Static workspaces island: always shows 1-10, never resizes.
# Replaces internal/i3 (which can only list workspaces that exist -
# i3 destroys empty ones, so pills 4-8 would vanish).
# Runs as a tail module: prints one line per state change, polybar
# renders the latest line. Clicking a pill switches to it.

render() {
  i3-msg -t get_workspaces 2>/dev/null | python3 -c '
import json, sys
try:
    ws = json.load(sys.stdin)
except Exception:
    ws = []
by_num = {}
for w in ws:
    by_num[w.get("num")] = w
PINK = "#f5c2e7"
SOLID = "#1e1e2e"
SURFACE = "#313244"
FG = "#cdd6f4"
OVERLAY = "#6c7086"
RED = "#f38ba8"
out = []
for n in range(1, 11):
    w = by_num.get(n, {})
    focused = w.get("focused", False)
    visible = w.get("visible", False)
    urgent = w.get("urgent", False)
    label = f"  {n}  "
    if urgent:
        pill = f"%{{B{RED}}}%{{F{SOLID}}}{label}%{{F-}}%{{B-}}"
    elif focused:
        pill = f"%{{B{PINK}}}%{{F{SOLID}}}{label}%{{F-}}%{{B-}}"
    elif visible:
        pill = f"%{{B{SURFACE}}}%{{F{FG}}}{label}%{{F-}}%{{B-}}"
    else:
        pill = f"%{{F{OVERLAY}}}{label}%{{F-}}"
    out.append(f"%{{A1:i3-msg workspace number {n}:}}{pill}%{{A}}")
print("".join(out), flush=True)
'
}

render
# Live updates: re-render on any workspace event (open/close/focus/urgent/move).
i3-msg -t subscribe -m '["workspace"]' 2>/dev/null | while read -r _; do
  render
done
