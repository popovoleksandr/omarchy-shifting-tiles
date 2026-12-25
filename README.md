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
- adds Pictures Folder, Settings, Preview and an on/off switch under
  Style > Screensaver in the Omarchy menu;
- creates `~/.config/omarchy-shifting-tiles/config.toml` if missing;
- installs a `post-update` hook that re-applies all of the above after
  `omarchy update`, without touching the on/off switch.

Every file it touches gets a one-time `.bak.omarchy-shifting-tiles` copy.
`omarchy refresh hyprland` or `omarchy refresh config` would remove the
blocks; run `omarchy-shifting-tiles setup` again afterwards.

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

## Commands

```
omarchy-shifting-tiles status            what is configured, and whether the override is active
omarchy-shifting-tiles preview           start it now on every monitor
omarchy-shifting-tiles pictures [PATH]   show or set the pictures folder (--select opens a chooser)
omarchy-shifting-tiles config            open the settings file
omarchy-shifting-tiles enable|disable|toggle
                                         switch between Shifting Tiles and Omarchy's own screensaver
omarchy-shifting-tiles render --out DIR  draw frames to PNG files without opening a window
omarchy-shifting-tiles setup|unsetup     install into, or remove from, Omarchy
```

`disable` keeps everything installed but hands the screensaver back to
Omarchy's `ttfx` animation; `unsetup` removes the links, the `PATH` blocks and
the menu entries, and keeps your settings file.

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
Omarchy's idle service tracks it like the stock
one: closing the windows before the lock deadline counts as activity.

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
- The pointer stays hidden after the screensaver was killed outright: it is
  hidden through Hyprland while the screensaver runs and restored when it
  ends; `hyprctl keyword cursor:invisible false` brings it back by hand, as
  does the next screensaver run.

## License

[MIT](LICENSE). This project is not affiliated with Omarchy.
