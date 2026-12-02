# nyx — Quickshell desktop shell

Config: `~/.config/quickshell/nyx` (run as `qs -c nyx`).
Stays on i3/X11. Polybar/i3blocks configs are left in place for rollback but
are no longer started by i3.

## Phase 1 — top bar (DONE)

Replaces polybar + i3blocks with one Quickshell process:

- left island: dynamic pills for existing workspaces, each showing an app
  glyph (or its number when empty) (native `Quickshell.I3`)
- centre island: clock button that opens the pastel dashboard (see below)
- right island: CPU, GPU, memory, volume from `scripts/stats.sh`
- floating-island look and Catppuccin Mocha palette preserved
- click-through window mask; i3 rules make shell surfaces sticky/floating

Control the centre island with `$mod+m` or:

```sh
qs -c nyx ipc call ui toggleCenter
qs -c nyx ipc call ui setCenter music   # or date
qs -c nyx ipc call ui getCenter
```

Useful commands:

```sh
qs -c nyx list          # running instance(s)
qs -c nyx log           # logs
qs -c nyx kill          # stop the shell
qs -c nyx -n -d         # start guarded + daemonized (what i3 runs)
```

Quick edits hot-reload automatically.

### Rollback

1. In `~/.config/i3/config`, restore `exec_always --no-startup-id ~/.config/polybar/launch.sh`
   and the old `$mod+m` binding to `center-mode-toggle.sh toggle`.
2. `i3-msg reload`, then `qs -c nyx kill`.

## Centre clock + Catppuccin dashboard (DONE)

The centre island now shows the time and opens a Catppuccin, tabbed dashboard on
click, `$mod+m`, or `qs -c nyx ipc call ui toggleDashboard`:

- **Dashboard** tab: time/date card, compact media card, and CPU/MEM/GPU rings.
  The middle card switches between Calendar and Lyrics; lyrics default on when
  synced lyrics are found for the current track (via the `lyrics` CLI).
  Word-level LRC timings highlight each word as it is sung. Click `TUI` in the
  Lyrics view (or `qs -c nyx ipc call ui openLyricsTui`) to open the real
  `lyrics` terminal UI in a centered floating window.
- **Status** tab: OS, window manager, and uptime cards. No network calls.

Focusing another window closes the dashboard or control centre (a lightweight
`i3-msg` window-event subscription, no extra X windows, so opening stays fast).
`$mod+m` toggles the dashboard as well.

Colours live in `Dashboard/palette.js` (Catppuccin Mocha), matching the dark bar theme.

## Phase 2 — control centre (DONE)

Click the right island, press `$mod+Shift+p`, or run
`qs -c nyx ipc call ui togglePanel` to open a popup with:

- MPRIS media card with progress and controls
- native PipeWire volume slider + mute, output/input device cycling, mic mute,
  and per-application volume sliders
- wallpaper picker (click the `▧` icon in Quick Settings): searchable thumbnails
  from `~/Pictures/wallpapers`; selection is applied with `feh` and persists via
  `~/.fehbg` (i3 restores that instead of randomizing on login)
- Wi-Fi / Bluetooth tiles expand management sections (native NetworkManager
  and BlueZ APIs): power switches, Scan buttons, connect/disconnect/pair,
  saved-network password prompts
- system tray icons (StatusNotifierItem)

Brightness control is intentionally omitted: this machine has no
`/sys/class/backlight` device (external monitor only).

## Phase 3 — app launcher (DONE)

`$mod+d` / `$mod+space` (or `qs -c nyx ipc call ui toggleLauncher`) opens a
native launcher built on `DesktopEntries` + `ScriptModel`:

- live search by name/comment, arrow-key navigation, Enter to launch, Esc to close
- theme icons with a text fallback when an icon is missing
- focus is grabbed via i3 (`[title="nyx-launcher"] focus`)

## Phase 4 — notifications + OSD (DONE)

- Quickshell owns `org.freedesktop.Notifications` (xfce4-notifyd was disabled
  via a user systemd unit + `Hidden=true` autostart override).
- Notification cards and the volume OSD are `PopupWindow`s anchored to the bar:
  i3 never manages them as windows and never cuts the tiling grid.
- Volume keys go through `scripts/volume.sh`, which shows the OSD.
- Test with `notify-send "Title" "Body"` or
  `qs -c nyx ipc call notify osd "83%"`.

## Phase 5 — lock screen (DONE)

`$mod+Shift+x` (or `qs -c nyx ipc call ui lock`) locks every monitor.
Each lock window is moved/fullscreened on its own output by
`scripts/lock-setup.sh`, which also gives it keyboard focus — so typing
actually reaches the password field. Authentication uses a dedicated PAM
stack at `pam.d/nyx` (`pam_unix.so`); wrong passwords show inline feedback.

light-locker is already disabled (`Hidden=true` in `~/.config/autostart`
and not running).

All five phases are now live.

## Desktop widgets + modes

Widget headers are gone — controls live in Quick Settings (`Widgets` pill:
visibility, frame, pin per widget) and in a right-click menu on each widget
(show/hide, card, pin, reset, close).

Click the `Widgets` pill in Quick Settings to toggle Clock / Stats / Media /
Lyrics widgets and pick a mode:

- **Focus** — only the clock
- **Gaming** — no widgets
- **Chill** — all enabled widgets

Widgets are unmanaged popups pinned below application windows (a small helper
sets `_NET_WM_STATE_BELOW`), so i3 never tiles them. Drag a widget by its card
to move it; positions, toggles and mode persist in Quickshell's state dir
(`widgets.conf`, outside the watched config folder so saving never triggers a
reload).
Lyrics widget shows the current line with word-level highlighting when available.
Stats widget uses circular CPU/MEM/GPU rings. Widget text colour adapts to the
current wallpaper's dominant colour for readability.

Wallpapers now crossfade briefly when applied from the picker.

## Animations

Popup fade-ins and fade-outs (control centre, dashboard, launcher, OSD and
notification cards), hover colour changes, dashboard tab fades, switch slides,
lyric scrolling and the media-art hover effect are on by default. Turn them
all off at once with
the **Anim** pill in Quick Settings, or over IPC:

```sh
qs -c nyx ipc call ui toggleAnimations
qs -c nyx ipc call ui setAnimations false
qs -c nyx ipc call ui getAnimations
```

The setting persists in `motion.conf` in Quickshell's state dir. With motion
off every animation duration becomes 0, so UI changes are instant.

## Notes

- `~/.config/picom/picom.conf` excludes all Quickshell surfaces from shadows
  and fade-in/out (`name = 'quickshell'`, `name *= 'nyx-'`, tooltips and
  fullscreen windows).

- The string you typed in chat during testing was **not** used or stored.
- If a phase ever needs to be rolled back, see the rollback section above;
  polybar/rofi configs are untouched on disk.
