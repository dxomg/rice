#!/usr/bin/env bash
# Symlink the visual dotfiles in this repo into $HOME.
# Existing files/directories are backed up before being replaced.
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="${HOME}"
MODE="link"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --copy) MODE="copy" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--copy] [--dry-run]"
      echo "  --copy     copy files instead of symlinking"
      echo "  --dry-run  show what would happen, change nothing"
      exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

BACKUP=""
if [ "$DRY_RUN" -eq 0 ]; then
  BACKUP="${HOME_DIR}/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
fi

install_path() {
  local src="$1" dst="$2"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "would install: $dst"
    return
  fi

  # Back up anything already at the destination (file, dir or stale symlink).
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname -- "$dst")"
    mv "$dst" "$BACKUP/$dst"
    echo "backed up: $dst -> $BACKUP/$dst"
  fi

  mkdir -p "$(dirname -- "$dst")"
  if [ "$MODE" = "copy" ]; then
    cp -a "$src" "$dst"
    echo "copied: $dst"
  else
    ln -s "$src" "$dst"
    echo "linked: $dst -> $src"
  fi
}

# Top-level dotfiles and directories.
for entry in .Xresources .xsessionrc .fehbg .gtkrc-2.0 .icons; do
  install_path "$REPO/$entry" "$HOME_DIR/$entry"
done

# Everything under .config/ gets mirrored into ~/.config/.
for entry in "$REPO"/.config/*; do
  [ -e "$entry" ] || continue
  install_path "$entry" "$HOME_DIR/.config/$(basename -- "$entry")"
done

if [ "$DRY_RUN" -eq 1 ]; then
  echo "Dry run complete — nothing was changed."
else
  echo "Done. Backups (if any): $BACKUP"
  echo "Reload i3 with: i3-msg reload"
fi
