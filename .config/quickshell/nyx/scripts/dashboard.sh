#!/bin/bash
# Local-only data providers for the pastel dashboard (no network calls).
export LC_ALL=C.utf8 2>/dev/null || true

case "$1" in
  distro)
    grep PRETTY_NAME /etc/os-release 2>/dev/null | cut -d= -f2- | tr -d '"'
    ;;
  uptime)
    uptime -p 2>/dev/null | sed 's/^up //'
    ;;
  cpu)
    top -bn1 2>/dev/null | grep "Cpu(s)" | awk '{print int($2+$4)}'
    ;;
  mem)
    free 2>/dev/null | awk '/Mem:/ {printf "%d", $3/$2*100}'
    ;;
  gpu)
    timeout 3 nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader 2>/dev/null | tr -d ' %' | head -1
    ;;
  *)
    echo "usage: $0 distro|uptime|cpu|mem|gpu" >&2
    exit 1
    ;;
esac
