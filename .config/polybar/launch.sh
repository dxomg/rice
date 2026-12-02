#!/bin/bash
# Launch floating polybar islands on every active monitor.
#   left   = STATIC 362px, always shows workspaces 1-10 (scripts/workspaces.sh)
#   middle = TWO islands: music (wide) + date (narrow); the toggle script
#            shows one and hides the other via IPC - instant, no rebuild
#   right  = measured cpu/gpu/ram/volume output
# Both middle islands stay truly centered.

source "$HOME/.config/polybar/scripts/bars-lib.sh"

pkill polybar >/dev/null 2>&1 || true
pkill -f 'polybar.*watch-workspaces' >/dev/null 2>&1 || true
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.5; done

polybar --list-monitors | while IFS=: read -r name geom _; do
  # geom looks like: 1600x900+1024+0 -> width is the part before 'x'
  w=$(mon_width "$geom")
  export_geometry "$w"

  start_bar shim "$name"
  start_bar left "$name"
  start_bar center-music "$name"
  start_bar center-date "$name"
  start_bar right "$name"
done

# Both middle islands start visible - hide the inactive one once IPC is up.
# (Left bar is static now - no watcher needed. Kill any stale watcher.)
sleep 1
apply_center_mode "$(center_mode)" >/dev/null 2>&1 &
pkill -f 'polybar.*watch-workspaces' >/dev/null 2>&1 || true
