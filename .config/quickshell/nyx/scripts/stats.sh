#!/bin/bash
# Data providers for the Quickshell bar. One Quickshell Process polls this
# script with a argument; the script prints a single ready-to-render line.
# Every external command is wrapped in timeout so a hung sensor can never
# stall the bar.

export LC_ALL=C.utf8 2>/dev/null || true

case "$1" in
  cpu)
    usage=$(timeout 3 top -bn1 2>/dev/null | grep "Cpu(s)" | awk '{print int($2+$4)}')
    temp=$(timeout 3 sensors 2>/dev/null | grep "Package id 0" | grep -oP '(?<=\+)[0-9.]+' | head -1)
    printf ' %s%% %s°C\n' "${usage:-0}" "${temp:-?}"
    ;;
  gpu)
    util=$(timeout 3 nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null | tr -d ' %' | head -1)
    temp=$(timeout 3 nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader 2>/dev/null | tr -d ' ' | head -1)
    printf '󰢮 %s%% %s°C\n' "${util:-0}" "${temp:-?}"
    ;;
  mem)
    timeout 3 free -h 2>/dev/null | awk '/Mem:/ {printf " %s/%s\n", $3, $2}'
    ;;
  vol)
    if timeout 3 pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -q yes; then
      printf '  MUTED\n'
    else
      vol=$(timeout 3 pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | awk -F'/' '{print $2}' | head -n1 | tr -d ' %')
      if [ -n "$vol" ] && [ "$vol" -ge 50 ]; then icon=""
      elif [ -n "$vol" ] && [ "$vol" -gt 0 ]; then icon=""
      else icon=""; fi
      printf '%s  %s%%\n' "$icon" "${vol:-0}"
    fi
    ;;
  bat)
    timeout 3 acpi -b 2>/dev/null | head -1 | awk -F', ' '{print "󰂄 " $2}'
    ;;
  *)
    echo "usage: $0 cpu|gpu|mem|vol|bat" >&2
    exit 1
    ;;
esac
