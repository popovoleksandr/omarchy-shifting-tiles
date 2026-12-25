# Shifting Tiles for Omarchy

A screensaver for [Omarchy](https://omarchy.org) in the spirit of macOS
"Shifting Tiles": a grid of tiles filled with your pictures, where one tile
at a time pushes in a new picture. Horizontal pictures take two cells side by
side, vertical and square ones take one; when the new picture has a different
shape, two tiles merge or one splits as part of the push. It takes its looks
from your Omarchy setup: the gaps and the accent border of a focused Hyprland
window, the colours of the current theme, and now and then a tile with your
Omarchy logo (the same text the stock screensaver animates).

It replaces Omarchy's terminal screensaver through the same entry point the
Omarchy shell uses, so the idle timer in `shell.json`, the lock timer, the
menu entries (System > Screensaver, Toggle > Screensaver) and the
`screensaver-off` toggle all keep working. Any key, mouse movement, click or
scroll ends it; so does the lock screen.

## Install

Needs Omarchy with Hyprland, Python 3 with GTK 4 bindings (`python-gobject`,
on every Omarchy install), `jq` and `socat` (also stock).

```bash
git clone https://github.com/popovoleksandr/omarchy-shifting-tiles.git ~/Projects/omarchy-shifting-tiles
~/Projects/omarchy-shifting-tiles/install.sh
```

The installer (`omarchy-shifting-tiles setup`):

- links `omarchy-launch-screensaver` into
  `~/.local/share/omarchy-shifting-tiles/override/` and puts that folder
  first on `PATH` through marked blocks in `~/.bashrc` (for the login shells
  the Omarchy shell spawns, effective at once) and `~/.config/hypr/hyprland.lua`
  (for menu and keybinding launches, effective at the next login);
- links the `omarchy-shifting-tiles` command into `~/.local/bin`;
- adds Pictures Folder, Settings, Preview, an on/off switch and a switch for
  the lock screen blur under Style > Screensaver in the Omarchy menu;
- creates `~/.config/omarchy-shifting-tiles/config.toml` if missing;
- installs a `post-update` hook that re-applies all of the above after
  `omarchy update`, without touching the on/off switch.

Every file it touches gets a one-time `.bak.omarchy-shifting-tiles` copy.
`omarchy refresh hyprland` or `omarchy refresh config` would remove the
blocks; run `omarchy-shifting-tiles setup` again afterwards.

What takes effect when:

- The idle screensaver is Shifting Tiles as soon as the installer has run.
- Launches from the menu and from a keybinding follow at the next login.
- The blurred screensaver on the lock screen is **not** switched on by the
  installer, because it replaces Omarchy's lock screen with a copy (see
  [Lock screen](#lock-screen)). `omarchy-shifting-tiles lock-blur on`, or its
  switch in the menu, turns it on. That takes effect at once, with no new
  login, and it stays on across `omarchy update`.

Try it right away:

```bash
omarchy-shifting-tiles preview
```

## Pictures folder

The screensaver shows the pictures in one folder, subfolders included. Set
the full path in any of these ways:

- Omarchy menu: Style > Screensaver > Pictures Folder (opens a folder chooser);
- `omarchy-shifting-tiles pictures /full/path/to/folder`;
- edit `pictures = "..."` in `~/.config/omarchy-shifting-tiles/config.toml`
  (`omarchy-shifting-tiles config` opens it in your editor).

The default is `~/Pictures`. Screenshots and hidden folders are skipped
(`exclude` in the settings). When the folder holds no pictures, the current
theme's backgrounds are shown instead (`fallback_to_theme`; set
`all_themes = true` to draw on every installed theme's backgrounds). Theme
wallpapers that are just the Omarchy word mark are skipped; the logo tile is
the only logo on screen.

`omarchy-shifting-tiles pictures` prints the folder and how many pictures it
found; `omarchy-shifting-tiles status` shows everything in use.

No picture is on screen twice at the same time, as long as the folder holds
at least as many pictures as there are tiles:

- a tile waits for the next picture to be decoded rather than repeat one, and
  a picture still sliding out of one tile does not slide into another;
- a picture comes back only after the rest of the folder has had its turn;
- files that are byte for byte copies of another (`photo (1).jpg` beside
  `photo.jpg`) are left out, and `status` says how many;
- with several monitors, each one takes its own share of the folder, drawn
  afresh at every start, so two monitors do not show the same picture either.
  That takes 8 pictures more than a full grid for every monitor; with fewer,
  the monitors all draw on the whole folder.

A folder with fewer pictures than tiles does get repeats, spread as evenly as
they can be.

## Settings

`~/.config/omarchy-shifting-tiles/config.toml`, read each time the
screensaver starts. All keys are optional; the file installed by `setup`
lists them with their defaults:

| Section | What it controls |
|---|---|
| top level | `pictures`, `recursive`, `exclude`, `fallback_to_theme`, `all_themes`, `pool` (pictures decoded at once) |
| `[grid]` | the grid dimension `columns` x `rows` (0 = automatic from `tile_size`); `wide_from`, the width-to-height ratio from which a picture counts as horizontal and takes two cells; `gap`, `margin`, `border`, `rounding` |
| `[motion]` | `interval` between shifts, `duration` of a shift, `transition` (`push`, `fade`, `mixed`), `drift` pan/zoom and its `zoom` |
| `[branding]` | the logo tile: `enabled`, `every` (one in N shifts), `file` |
| `[colors]` | overrides for `background`, `accent`, `logo_text`, `logo_background`; empty means the theme's colour |
| `[exit]` | `keyboard`, `mouse`, `mouse_threshold` |
| `[lock]` | `blur`, how blurred the screensaver is on the lock screen (see [Lock screen](#lock-screen)) |

Colours come from `~/.local/state/omarchy/current/theme/colors.toml`, so a
theme change is picked up at the next start.

### Grid dimension

```toml
[grid]
columns = 5
rows = 3
```

Both set gives a fixed grid on every monitor. With `columns = 0` the number of
columns follows `tile_size` (cells about that many pixels wide), and with
`rows = 0` the rows are chosen to make the cells square-ish.
`omarchy-shifting-tiles status` prints the resulting grid per monitor.
Horizontal pictures take two cells of a row; a grid with one column shows
everything in single cells.

## Lock screen

Omarchy's lock screen (where you type your password) shows the wallpaper,
blurred. With `lock-blur` on it shows the screensaver instead, as blurred as
you set:

```
omarchy-shifting-tiles lock-blur on     # or the menu: Style > Screensaver > Blur Screensaver on Lock Screen
omarchy-shifting-tiles lock-blur off
```

It is off until you switch it on; installing does not. Switching takes effect
at once, for the very next lock, with no new login: the bar flickers once
while the shell takes the changed lock screen in. It stays as you set it
across `omarchy update`, and `omarchy-shifting-tiles lock-blur` says which
way it is.

```toml
[lock]
blur = 50       # 0 = sharp ... 100 = as blurred as Omarchy's own lock screen
always = true   # false: only a lock that comes up over the running screensaver
```

What is behind the prompt is a still. A lock that comes up over the running
screensaver shows the tiles as they were at that moment. Any other lock (the
lock key, the menu, closing the lid) shows the screensaver's last picture, or,
before the screensaver has run once, a picture of it that `lock-blur on` draws
off screen. With `always = false` such a lock shows the wallpaper as before.
The settings are read each time the screensaver starts.

Omarchy has no setting for what its lock screen draws, so `lock-blur on`
works on a copy of it: Omarchy's lock screen plugin, copied to
`~/.config/omarchy/plugins/<you>.lock-<letters>` the way `omarchy plugin clone
omarchy.lock` copies it, which the shell then runs instead of its own. This
add-on adds one file to the copy (`ShiftingTilesBackdrop.qml`) and a `Loader`
for it to `LockView.qml`. Nothing about how the password is checked changes.
While the screensaver runs it saves a small picture of itself every second or
two under `$XDG_RUNTIME_DIR/omarchy-shifting-tiles/`, once its grid has filled,
and as it ends it moves the last one to
`~/.local/state/omarchy-shifting-tiles/lock/`. The copy shows the first of
the two it finds. With `always = false` nothing is kept: the picture is
removed once the session is unlocked.

The Omarchy shell reads a plugin's files once and keeps what it read until it
restarts, and it keeps the lock screen loaded while it reloads its other
plugins. A copy that is changed after the shell has seen it therefore goes on
running as it was. That is why the copy is not made with `omarchy plugin clone`
itself (which shows the shell the plain copy first), why it gets a new folder
name every time it is made, and why an edit of yours to the copy does nothing
until the shell restarts. `lock-blur on` reports success only after the lock
screen that is running has itself confirmed that it has the addition; when it
has not, the copy is removed again and Omarchy's own lock screen stays.

A copy does not follow Omarchy's updates by itself. So `setup`, which the
post-update hook runs after every `omarchy update`, and the launcher make the
copy anew from the new original whenever that has changed. When a new Omarchy
no longer has the place for the addition, they remove the copy and Omarchy's
own lock screen is back. The lock screen is never swapped while the screen is
locked, and a copy of the lock screen that you made yourself is left alone.

## Commands

```
omarchy-shifting-tiles status            what is configured, and whether the override is active
omarchy-shifting-tiles preview           start it now on every monitor
omarchy-shifting-tiles pictures [PATH]   show or set the pictures folder (--select opens a chooser)
omarchy-shifting-tiles config            open the settings file
omarchy-shifting-tiles enable|disable|toggle
                                         switch between Shifting Tiles and Omarchy's own screensaver
omarchy-shifting-tiles lock-blur on|off  the lock screen shows the screensaver, blurred
omarchy-shifting-tiles render --out DIR  draw frames to PNG files without opening a window
omarchy-shifting-tiles setup|unsetup     install into, or remove from, Omarchy
```

`disable` keeps everything installed but hands the screensaver back to
Omarchy's `ttfx` animation; `unsetup` removes the links, the `PATH` blocks and
the menu entries and the lock screen copy, and keeps your settings file.

## How it works

`bin/omarchy-launch-screensaver` mirrors Omarchy's launcher: it focuses each
monitor in turn, starts one `omarchy-shifting-tiles run` window there with the
Wayland app id `org.omarchy.screensaver`, and waits for Hyprland's
`openwindow` event before moving on. Every window gets the same `--session`
number, from which they work out the same split of the pictures between the
monitors. Before any of that it closes whatever panel of the Omarchy shell is
open (the network panel, a menu, the app grid): those sit on the overlay
layer, above every window, and hold the keyboard. The window asks for
fullscreen itself, and the launcher sets it when Hyprland did not grant it,
which happens to a window that maps while a layer surface has the keyboard.
The launcher only focuses a window that Hyprland did not focus itself, because
focusing by command also moves the pointer to the middle of the window, and
the screensaver gives the pointer a moment to settle before it counts a move
as yours.

The lock still comes `idle.lock` seconds after you stopped using the computer
(`~/.config/omarchy/shell.json`), but the screensaver has to ask for it.
Hyprland tells idle timers of "activity" whenever a window opens or closes,
Omarchy's idle service then calls its lock off and starts counting again, and
the lock would come `idle.screensaver` seconds late. (Omarchy's own
screensaver is a layer surface, which does not have that effect.) So the
launcher passes the screensaver the time the lock is due, and the screensaver
runs `omarchy-system-lock` then, unless idle has been switched off or an app
is holding it by that time. A screensaver started from the menu or with
`preview` never asks for the lock.

Each window is a GTK 4 widget that draws with the GPU through GSK. Pictures
are decoded in a background thread, scaled down to what a tile needs, and
kept in a rotating pool: a picture leaves it once it has been on screen, and
the next one from a shuffled list takes its place. The window ends itself on input, when another window
or the lock screen takes the focus, and takes the other monitors' windows
down with it.

## Troubleshooting

- `omarchy-shifting-tiles status` says the override is not active in this
  shell: open a new terminal. The Omarchy shell starts the screensaver from a
  fresh login shell, which already sees it.
- The menu's System > Screensaver still shows the terminal screensaver: that
  path reads `PATH` from Hyprland, which picks up the change at the next login.
- `omarchy launch screensaver` from a terminal always runs Omarchy's own
  launcher directly; use `omarchy-shifting-tiles preview` instead.
- Nothing but the logo tile: no pictures were found. Check the folder with
  `omarchy-shifting-tiles pictures`.
- Stuck fullscreen (it should never happen): Super+W closes the window.
- The terminal screensaver is back: check `omarchy-shifting-tiles status`. If
  it says "disabled (toggle)", the "Use Shifting Tiles" switch in the menu was
  clicked; `omarchy-shifting-tiles enable` turns it back on.
- Nothing appears when it should: `~/.local/state/omarchy-shifting-tiles/run.log`
  holds the last window's messages, including why it exited.
- Neither the screensaver nor the lock comes: something is holding idle. A
  browser tab that plays video does, and so does Omarchy's Stay Awake switch.
  `omarchy-shell idle status` names it under `appInhibitors` and `stayAwake`.
- The lock screen shows the wallpaper: `omarchy-shifting-tiles lock-blur`
  says whether the blur is on, and `lock-blur on` switches it on again, for
  instance after an Omarchy update that it could not follow.
- The pointer stays hidden after the screensaver was killed outright: it is
  hidden through Hyprland while the screensaver runs and restored when it
  ends; `hyprctl keyword cursor:invisible false` brings it back by hand, as
  does the next screensaver run.

## License

[MIT](LICENSE). This project is not affiliated with Omarchy.
