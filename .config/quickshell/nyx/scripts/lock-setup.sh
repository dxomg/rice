#!/bin/bash
# Put one lock window on its own monitor, fullscreen it, then focus it.
# Called with the ShellScreen name (e.g. DP-0).
name="$1"
[ -z "$name" ] && exit 1

sleep 0.25
i3-msg "[title=\"nyx-lock-$name\"] move to output $name" >/dev/null 2>&1
i3-msg "[title=\"nyx-lock-$name\"] fullscreen enable" >/dev/null 2>&1
i3-msg "[title=\"nyx-lock-$name\"] focus" >/dev/null 2>&1
