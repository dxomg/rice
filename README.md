# rice

<p align="center">
  <img src="assets/preview.png" alt="Desktop preview" width="100%">
</p>

The dotfiles that make up my desktop's **look and feel** — window manager,
shell, status bar, launcher, compositor, terminal, themes and system monitors.

Everything is stored at the same relative path as in `$HOME`, so `install.sh`
can simply symlink it into place.

## What's inside

| Path | What it does |
| --- | --- |
| `.config/i3/` | i3 window manager config + helper scripts (and the vendored `i3-alternating-layout` plugin) |
| `.config/quickshell/nyx/` | **nyx**, the active Quickshell desktop shell: top bar, launcher, lock screen, dashboard, notifications, wallpaper picker, lyrics |
| `.config/polybar/` | status-bar islands and scripts — kept for rollback, not started by i3 |
| `.config/i3blocks/` | i3blocks config — also kept for rollback |
| `.config/rofi/` | launcher config + Catppuccin themes |
| `.config/picom/` | compositor: rounded corners, shadows, fading |
| `.config/alacritty/` | terminal config |
| `.config/gtk-3.0/`, `.config/gtk-4.0/`, `.gtkrc-2.0` | GTK cursor/theme settings |
| `.config/qt5ct/` | Qt theme (Catppuccin Mocha Pink, Darkly style) |
| `.config/btop/` | btop system monitor config (Tokyo Storm theme) |
| `.config/cava/` | audio visualizer config + shaders |
| `.config/terminal-lyrics/` | terminal lyrics appearance |
| `.Xresources`, `.xsessionrc`, `.icons/default/` | X11 cursor theme (Bibata Modern Classic) |
| `.fehbg` | wallpaper (currently `~/Pictures/wallpapers/dark-waves.jpg`) |

Wallpapers themselves are **not** committed — they are large binaries and live
in `~/Pictures/wallpapers/`. The lock-screen/picker scripts expect that folder.

## Install

```sh
git clone https://github.com/dxomg/rice.git
cd rice
./install.sh
```

`install.sh` creates symlinks from `$HOME` into this repo. It never deletes
anything: existing files are backed up to `~/.dotfiles-backup-<timestamp>/`
before being replaced. Pass `--copy` to copy files instead of symlinking, or
`--dry-run` to preview.

After installing, reload the relevant programs:

```sh
i3-msg reload
xrdb -merge ~/.Xresources
~/.config/polybar/launch.sh   # only if you roll back to polybar
qs -c nyx kill && qs -c nyx -n -d
```

## Dependencies

- **WM/shell:** `i3`, `quickshell` (`qs`), `picom`, `dex`
- **Bar/launcher:** `rofi`, `polybar`, `i3blocks` (rollback only)
- **Terminal/tools:** `alacritty`, `btop`, `cava`, `feh`, `xrandr`, `x11vnc`
- **Look:** Bibata cursors (`Bibata-Modern-Classic`), GTK/Qt dark themes,
  Catppuccin Mocha palette, `tokyo-storm.theme` for btop
- **Extras used by nyx:** `lyrics` CLI, `pam_unix`, Python 3 for the widget scripts

Some configs contain absolute paths from my machine (`/home/dxomg`, e.g. in
`.fehbg` and `.config/i3/config`). If you're not me, replace them with your own
`$HOME` path after install.

`i3/scripts/screen.sh` needs SSH credentials for its "PC" mode. They are not in
this repo: set `RICE_SSH_TARGET` / `RICE_SSH_PASS`, or put the password in
`~/.config/i3/.ssh_pass` (gitignored). Set `RICE_VNC_HOST` for the VNC endpoint.

## Notes

This is a curated visual-only repo. The old `dxomg/dotfiles` repo is an
unrelated, unmaintained dump of browser profiles and is left untouched.
