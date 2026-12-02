#!/bin/bash
# Volume key handler with Quickshell OSD feedback.
export LC_ALL=C.utf8 2>/dev/null || true

case "$1" in
  up)   pactl set-sink-volume @DEFAULT_SINK@ +5% >/dev/null 2>&1 ;;
  down) pactl set-sink-volume @DEFAULT_SINK@ -5% >/dev/null 2>&1 ;;
  mute) pactl set-sink-mute @DEFAULT_SINK@ toggle >/dev/null 2>&1 ;;
  *) echo "usage: $0 up|down|mute" >&2; exit 1 ;;
esac

if pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q yes; then
  text="MUTED"
else
  vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk -F'/' '{print $2}' | head -n1 | tr -d ' %')
  text="${vol:-0}%"
fi

qs -c nyx ipc call notify osd "$text" >/dev/null 2>&1 &
