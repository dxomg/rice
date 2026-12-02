#!/bin/bash
# List wallpaper image files, one absolute path per line.
export LC_ALL=C.utf8 2>/dev/null || true
find "$HOME/Pictures/wallpapers" -maxdepth 1 -type f \
  \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.gif' -o -iname '*.webp' \) \
  -print 2>/dev/null | sort
