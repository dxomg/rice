#!/bin/bash
# Shared helpers for polybar islands.
# Source from launch.sh, center-mode-toggle.sh:
#   source "$HOME/.config/polybar/scripts/bars-lib.sh"
#
# Left island is STATIC (362px, always 1-10 via scripts/workspaces.sh).
# Middle/right islands auto-fit: polybar has no content-based auto width
# (width must be px or %), so we measure real module output and size each
# island window to fit.
#
# The middle has TWO permanent islands (music-wide + date-narrow) and the
# toggle only flips bar visibility via IPC - no restarts, so switching is
# instant with no flash or gap.

POLYBAR_DIR="$HOME/.config/polybar"
MODE_FILE="${XDG_CACHE_HOME:-$HOME/.cache}/polybar-center-mode"

# Current middle-island mode, defaults to music.
center_mode() {
  local m
  m=$(cat "$MODE_FILE" 2>/dev/null | tr -d '[:space:]')
  [ "$m" = "date" ] && echo date || echo music
}

# Number of existing i3 workspaces (i3 destroys empty ones, so this varies).
ws_count() {
  local n
  n=$(i3-msg -t get_workspaces 2>/dev/null | python3 -c 'import json,sys; print(len(json.load(sys.stdin)))' 2>/dev/null)
  if ! [ "$n" -ge 1 ] 2>/dev/null; then
    n=$(i3-msg -t get_workspaces 2>/dev/null | grep -o '"num"' | wc -l)
  fi
  if ! [ "$n" -ge 1 ] 2>/dev/null; then n=5; fi
  echo "$n"
}

# Left island is STATIC: always 362px, always fits all 10 pills.
# (i3 destroys empty workspaces, so the old dynamic fit + internal/i3
# could only show existing ones - now scripts/workspaces.sh renders 1-10.)
left_width_for() {
  echo 362
}

# Right island (tight): measure the real script output. JetBrainsMono is
# monospace, so chars * ~8px at size 9 is accurate; +20 covers the tight
# bar/module padding (padding 1 + 1px module gaps). Volume is measured live
# (5 cells normal, 7 when MUTED) so there's no worst-case slack.
right_width_for() {
  local cpu gpu mem vol total w
  cpu=$("$POLYBAR_DIR/scripts/cpu.sh" 2>/dev/null | head -n 1)
  gpu=$("$POLYBAR_DIR/scripts/gpu.sh" 2>/dev/null | head -n 1)
  mem=$("$POLYBAR_DIR/scripts/memory.sh" 2>/dev/null | head -n 1)
  vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -o '[0-9]*%' | head -1)
  if pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -qi 'yes'; then
    vol=7
  elif [ -n "$vol" ]; then
    vol=$((${#vol} + 2))
  else
    vol=5
  fi
  total=$((${#cpu} + ${#gpu} + ${#mem} + vol))
  w=$((total * 8 + 20))
  [ "$w" -lt 240 ] && w=240
  [ "$w" -gt 560 ] && w=560
  echo "$w"
}

# compute_geometry <monitor_px>
# Echoes: left_w left_x music_w music_x date_w date_x right_w right_x title_max
# Both middle islands stay truly centered; toggling shows one bar and hides
# the other, so each always auto-fits its own content.
compute_geometry() {
  local w=$1
  local side=$((w / 200)) gap=$((w / 100))
  local left_w left_x music_w music_x date_w date_x right_w right_x title_max

  left_w=$(left_width_for "$(ws_count)")
  left_x=$side

  # Music island: "artist - title (pos / len)" scrolling marquee needs room.
  music_w=480; title_max=48
  if [ "$w" -lt 1400 ]; then music_w=300; title_max=30; fi
  music_x=$(((w - music_w) / 2))

  # Date island: "Mon 06 Oct  03:25 AM" (~20 chars) + toggle icon.
  date_w=240
  [ "$w" -lt 1400 ] && date_w=220
  date_x=$(((w - date_w) / 2))

  right_w=$(right_width_for)
  right_x=$((w - side - right_w))

  # Safety: if the truly centered MUSIC island (the wider one - date always
  # fits wherever music fits) would overlap a neighbour, shrink it (and its
  # title budget) so it stays centered.
  local left_limit=$((left_x + left_w + gap))
  local right_limit=$((right_x - gap))
  if [ $((music_x + music_w)) -gt $right_limit ] || [ "$music_x" -lt "$left_limit" ]; then
    local half_left=$((w / 2 - left_limit))
    local half_right=$((right_limit - w / 2))
    local max_music_w
    if [ "$half_left" -gt "$half_right" ]; then
      max_music_w=$((half_right * 2))
    else
      max_music_w=$((half_left * 2))
    fi
    if [ "$max_music_w" -ge 200 ]; then
      # Keep aspect: ~10px per title char at JetBrainsMono 9pt
      title_max=$((max_music_w / 10))
      [ "$title_max" -lt 20 ] && title_max=20
      [ "$title_max" -gt 48 ] && title_max=48
      music_w=$max_music_w
      music_x=$(((w - music_w) / 2))
    else
      music_x=$((left_x + left_w + gap))
    fi
  fi

  echo "$left_w $left_x $music_w $music_x $date_w $date_x $right_w $right_x $title_max"
}

# Start one bar; expects geometry env (see export_geometry),
# $1 = bar name, $2 = monitor name.
start_bar() {
  MONITOR="$2" \
    BAR_LEFT_W="$BAR_LEFT_W" BAR_LEFT_X="$BAR_LEFT_X" \
    BAR_CENTER_MUSIC_W="$BAR_CENTER_MUSIC_W" BAR_CENTER_MUSIC_X="$BAR_CENTER_MUSIC_X" \
    BAR_CENTER_DATE_W="$BAR_CENTER_DATE_W" BAR_CENTER_DATE_X="$BAR_CENTER_DATE_X" \
    BAR_RIGHT_W="$BAR_RIGHT_W" BAR_RIGHT_X="$BAR_RIGHT_X" \
    BAR_TITLE_MAX="$BAR_TITLE_MAX" \
    polybar --reload "$1" &
}

# Export geometry for one monitor ($1 = width px).
export_geometry() {
  # shellcheck disable=SC2086
  read -r BAR_LEFT_W BAR_LEFT_X BAR_CENTER_MUSIC_W BAR_CENTER_MUSIC_X BAR_CENTER_DATE_W BAR_CENTER_DATE_X BAR_RIGHT_W BAR_RIGHT_X BAR_TITLE_MAX \
    <<< "$(compute_geometry "$1")"
  export BAR_LEFT_W BAR_LEFT_X BAR_CENTER_MUSIC_W BAR_CENTER_MUSIC_X BAR_CENTER_DATE_W BAR_CENTER_DATE_X BAR_RIGHT_W BAR_RIGHT_X BAR_TITLE_MAX
}

# Monitor width in px from a `polybar --list-monitors` geom (e.g. 1600x900+0+0).
mon_width() {
  echo "$1" | awk -Fx '{print $1}'
}

# PIDs of running middle bars: $1 = center-music | center-date.
middle_pids() {
  pgrep -f "^polybar --reload $1\$" 2>/dev/null
}

# Show the $1 (music|date) middle bars, hide the others. Whole-bar IPC, so
# the switch is instant - no restart, no flash, no gap. Targeted per-PID so
# shim/left/right are never touched (a broadcast hide would blank everything).
apply_center_mode() {
  local mode=$1 show hide p m
  if [ "$mode" = "date" ]; then
    show="center-date"; hide="center-music"
  else
    show="center-music"; hide="center-date"
  fi
  for m in $hide; do
    for p in $(middle_pids "$m"); do
      polybar-msg -p "$p" cmd hide >/dev/null 2>&1
    done
  done
  for m in $show; do
    for p in $(middle_pids "$m"); do
      polybar-msg -p "$p" cmd show >/dev/null 2>&1
    done
  done
}

# Restart all left bars with freshly measured workspace-count widths.
# Kept for compatibility - left bar is static now, so this is a no-op.
restart_left_bars() {
  return 0
}
