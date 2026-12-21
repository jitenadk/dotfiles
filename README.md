# My dotfiles

A desktop shell written from scratch for Quickshell and Hyprland.

New here? Read [docs/GUIDE.md](docs/GUIDE.md): how the files fit together and how to add things.

## Try it
`./try.sh` swaps it in for Caelestia, keys included. Press Ctrl+C in that terminal to swap back.
The shell loads its keys again after every Hyprland reload, so Caelestia's can't take them back while you try it.

## The look
Three glass islands float along the top: workspaces on the left, the clock and music in
the middle, status on the right. Every surface has the same **leaf** shape: two corners
round, two tight (Round and Square are in Settings > Look). Each island stretches into its
panel: the middle one becomes the launcher, dashboard, settings or key list, the right one
the control center or power menu. Volume and brightness show inside the middle island.

Point at a bar widget and a glass **hover card** shows its details: the month under the
clock, graphs under the system rings, the windows on a workspace, the song with its buttons.
The card glides from widget to widget as you move along the bar.

The **side panel** (`SUPER+B`) slides in from the edge: notifications by app, notes that
save as you type, a focus timer, and the computer's health with the busiest programs.

The desktop has a large clock with the date, weather and what's playing.
Move the islands to any edge in Settings > Bar, or hide them with `SUPER+SHIFT+B`.

## Customize
| What | Where |
|---|---|
| Anything in the Settings panel | the gear in the control center, or `shell/settings.json` (applies on save) |
| Colours | copy a file in `shell/themes/`; it appears in Settings |
| A new bar widget | add `shell/widgets/Name.qml`, then add `Name` in Settings > Widgets |
| A hover card for it | set `tip: "text"` on a Button or Pill, or `tipCard: MyCard {}` (cards are in `shell/cards/`) |
| A new setting | add a property in `shell/config/Config.qml` |
| Panels | `shell/panels/`; `ShellWindow.qml` decides which island each one grows from |

Smallest widget:

```qml
import qs.components
import qs.config

Button { icon: "favorite"; tint: Theme.accent; tip: "Says hi"; onClicked: console.log("hi") }
```

Icon names: https://fonts.google.com/icons

## Bar widgets
Add, remove and order them in Settings > Widgets:
ActiveWindow, Battery, Bluetooth, Clipboard, Clock, ColorPicker, Dnd (do not disturb), HideBar, KeepAwake,
Keyboard, KeysHelp, Launcher, Media, NetSpeed, Network, NightLight (scroll for warmth), Notifications,
PowerProfile, Recording, Screenshot, Separator, Session, Sidebar, Spacer, Status (network, Bluetooth,
volume and battery together), SysMon, Temperature, Timer (shows while the focus timer runs), Tray,
Volume, Wallpaper (next; right click for random), Weather, Workspaces (dots or numbers).

## Launcher
Type to find apps. `>` commands (themes, wallpaper, timer, notes, lock...), `;` clipboard, `=` calculator,
`:` emoji, `#` open windows, `?` web search. While it's open, another mode's key switches to it:
`SUPER+V` in the launcher shows the clipboard, and the same key again closes it.

## Keybinds
| Keys | Does |
|---|---|
| `SUPER+/` | **every key, with what it does** (read live from Hyprland) |
| `SUPER+Space` / `SUPER+V` / `SUPER+.` / `SUPER+Tab` | launcher / clipboard / emoji / find an open window |
| `SUPER+A` / `SUPER+N` / `SUPER+B` / `SUPER+K` | dashboard / control center / side panel / settings |
| `SUPER+SHIFT+B` / `SUPER+SHIFT+N` | hide or show the bar / do not disturb |
| `SUPER+SHIFT+W` / `SUPER+SHIFT+T` | next wallpaper / start or pause the focus timer |
| `SUPER+Return` `W` `C` `E` | terminal, browser, editor, files |
| `SUPER+Q` / `SUPER+F` | close / fullscreen |
| `SUPER+1..0`, with `SHIFT` | go to workspace, send window there |
| `SUPER+S` / `SUPER+D` / `SUPER+R` | scratchpad / chat / to-do |
| `Print` / `SUPER+SHIFT+S` | screenshot of the screen / an area (the screen freezes while you choose) |
| `CTRL+ALT+R` | start or stop recording |
| `SUPER+L` / `SUPER+SHIFT+L` | lock / sleep (`SUPER+ALT+L` opens hyprlock if the lock screen ever fails) |
| `CTRL+ALT+Delete` or `SUPER+Escape` | power menu |

They are in `hypr/keybinds.lua`, and the ones that use the shell in `hypr/shellbinds.lua`.
The text after each key is what `SUPER+/` shows.

## Use it full-time
`./install.sh` links these into `~/.config`, keeping whatever was there as `*.before-dotfiles`:
`hypr`, `foot`, `fastfetch`, and fish's `config.fish` and greeting. Then log out and in.
Settings for one computer only can go in `~/.config/fish/local.fish`.
`./install.sh --undo` goes back. If the desktop won't start, press `CTRL+ALT+F3`, log in and run the undo there.
Don't run `caelestia update` while it's installed: it would write into this repo.

## Needs
Hyprland, Quickshell, matugen, cliphist, wl-clipboard, libqalculate, brightnessctl, hyprlock, hypridle, uwsm,
grim, slurp, swappy, jq, gpu-screen-recorder, hyprpicker, polkit-gnome, gnome-keyring, trash-cli,
and the fonts Google Sans Flex, JetBrainsMono Nerd Font and Material Symbols Rounded
(any font works in Settings > Look). `try.sh` also expects Caelestia to be installed.
