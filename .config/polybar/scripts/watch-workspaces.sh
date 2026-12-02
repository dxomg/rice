#!/bin/bash
# Left-island auto-fit watcher: re-sizes the workspaces island whenever
# workspaces open/close (i3 destroys empty workspaces, so the pill count
# - and therefore the fitting width - changes over the session).
# Started by launch.sh; killed and restarted with it.

source "$HOME/.config/polybar/scripts/bars-lib.sh"

last=$(left_width_for "$(ws_count)")

i3-msg -t subscribe -m '["workspace"]' 2>/dev/null | while read -r _; do
  sleep 0.4  # let bursts of workspace events settle
  new=$(left_width_for "$(ws_count)")
  if [ "$new" != "$last" ]; then
    last=$new
    restart_left_bars >/dev/null 2>&1
  fi
done
