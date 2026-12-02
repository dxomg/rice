#!/bin/bash
# State/action helpers for the Quickshell control centre.
export LC_ALL=C.utf8 2>/dev/null || true

case "$1" in
  wifi-state)
    timeout 3 nmcli radio wifi 2>/dev/null | tr -d '[:space:]'
    ;;
  wifi-toggle)
    state=$(timeout 3 nmcli radio wifi 2>/dev/null | tr -d '[:space:]')
    if [ "$state" = "enabled" ]; then
      timeout 5 nmcli radio wifi off >/dev/null 2>&1
    else
      timeout 5 nmcli radio wifi on >/dev/null 2>&1
    fi
    ;;
  bt-state)
    if timeout 4 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
      echo on
    else
      echo off
    fi
    ;;
  wifi-ssid)
    nmcli -t -f ACTIVE,SSID device wifi list 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}'
    ;;
  bt-count)
    timeout 4 bluetoothctl devices Connected 2>/dev/null | wc -l | tr -d ' '
    ;;
  bt-toggle)
    state=$(timeout 4 bluetoothctl show 2>/dev/null | grep -q 'Powered: yes' && echo on || echo off)
    if [ "$state" = "on" ]; then
      timeout 5 bluetoothctl power off >/dev/null 2>&1
    else
      timeout 5 bluetoothctl power on >/dev/null 2>&1
    fi
    ;;
  *)
    echo "usage: $0 wifi-state|wifi-toggle|bt-state|bt-toggle" >&2
    exit 1
    ;;
esac
