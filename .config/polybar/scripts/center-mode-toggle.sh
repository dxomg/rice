#!/bin/bash
# Toggle middle polybar island between "music" and "date" modes.
# Usage: center-mode-toggle.sh [toggle|music|date|apply|status]
#   toggle (default) - flip mode, save, instantly show one island + hide other
#   music / date     - force a mode
#   apply            - show saved mode's island (used by launch.sh)
#   status           - print saved mode without touching polybar
#
# State file persists across restarts so launch.sh restores last mode.
# Both islands run permanently (auto-fit widths); switching is pure IPC.

source "$HOME/.config/polybar/scripts/bars-lib.sh"

cmd="${1:-toggle}"
case "$cmd" in
  status)
    center_mode
    ;;
  apply)
    apply_center_mode "$(center_mode)"
    ;;
  music|date)
    echo "$cmd" > "$MODE_FILE"
    apply_center_mode "$cmd"
    ;;
  toggle|"")
    # Debounce: one scroll gesture fires many events; ignore re-toggles
    # within a second so rapid scrolls cause a single switch.
    now=$(date +%s%N)
    last=$(cat "$MODE_FILE.ts" 2>/dev/null || echo 0)
    if [ "$last" -gt 0 ] 2>/dev/null && [ $(( (now - last) / 1000000 )) -lt 1000 ]; then
      exit 0
    fi
    date +%s%N > "$MODE_FILE.ts"
    cur=$(center_mode)
    if [ "$cur" = "music" ]; then
      echo "date" > "$MODE_FILE"
      apply_center_mode "date"
    else
      echo "music" > "$MODE_FILE"
      apply_center_mode "music"
    fi
    ;;
  *)
    echo "Usage: $0 [toggle|music|date|apply|status]" >&2
    exit 1
    ;;
esac
