# My dotfiles

A desktop shell written from scratch for Quickshell and Hyprland, with the Hyprland,
terminal and fish config around it.

## Docs
| Doc | For |
|---|---|
| [docs/CODEMAP.md](docs/CODEMAP.md) | **Where is the code**: the file behind the bar, each panel and widget, and a list of every file |
| [docs/GUIDE.md](docs/GUIDE.md) | **Making changes yourself**: QML in five minutes, recipes, keys, fixing errors, git |
| [docs/FEATURES.md](docs/FEATURES.md) | Everything the shell does and how to use it |
| [docs/KEYS.md](docs/KEYS.md) | Every key (also on screen: `SUPER + /`) |
| [docs/SETTINGS.md](docs/SETTINGS.md) | Every setting and its default |

## Try it
`./try.sh` swaps it in for Caelestia, keys included. Press Ctrl+C in that terminal to swap back.
The shell loads its keys again after every Hyprland reload, so Caelestia's can't take them back while you try it.

## The look
Three glass islands float along the top: workspaces on the left, the clock and music in
the middle, status on the right. Every surface has the same **leaf** shape: two corners
round, two tight (Round and Square are in Settings > Look). Each island stretches into its
panel: the middle one becomes the launcher, dashboard, settings or key list, the right one
the control center or power menu. Volume and brightness show inside the middle island;
point at that strip to scroll or drag the level.

Point at a bar widget and a glass **hover card** shows its details. The **side panel**
(`SUPER+N`) slides in with notifications, a to-do list and notes, a focus timer and the computer's health.
The desktop has a large clock with the date, weather and what's playing.

## Keys you'll use most
The rule: `SUPER` opens or does the thing, `SUPER + SHIFT` is the other version of the same key
or moves something, `SUPER + ALT` sizes and places the window, `SUPER + CTRL` is music,
recording and the system.

| Keys | Does |
|---|---|
| `SUPER + /` | **every key, with search** |
| `SUPER + Space` | launcher (`/` command palette, `;` clipboard, `=` maths, `:` emoji, `#` windows, `?` web) |
| `SUPER + SHIFT + Space` | command palette: every command, in groups |
| `SUPER + V` / `SUPER + Tab` | clipboard / find an open window |
| `SUPER + A` / `SUPER + N` / `SUPER + K` | control center / side panel (notifications, to-do, notes) / settings |
| `SUPER + SHIFT + A` | dashboard (or click the clock) |
| `SUPER + ]` / `SUPER + [` / `SUPER + SHIFT + M` | louder / quieter / mute (the media keys work too) |
| `SUPER + SHIFT + ]` / `SUPER + SHIFT + [` | brighter / dimmer |
| `SUPER + SHIFT + W` | wallpaper picker (`←` `→`, `Enter`, or type a name) |
| `SUPER + Return` `W` `E` | terminal, browser, files |
| `SUPER + Q` / `SUPER + F` / `SUPER + ALT + Space` | close / fullscreen / float |
| `SUPER + 1..0`, with `ALT` | go to workspace, move the window there |
| `Print` / `SUPER + SHIFT + S` | screenshot of the screen / an area |
| `SUPER + L` / `SUPER + Esc` | lock / power menu |

All of them: [docs/KEYS.md](docs/KEYS.md).

## Customize
Most things are in the Settings panel (`SUPER+K`) or `~/.config/myshell/settings.json` (applies on save). That file is yours: it lives outside the repo, so your city, wallpaper and other choices never get pushed.
Hyprland's gaps, apps, keyboard and cursor are in `hypr/settings.lua`.
For anything else, find the file in [docs/CODEMAP.md](docs/CODEMAP.md) and follow a recipe in
[docs/GUIDE.md](docs/GUIDE.md).

## Use it full-time
`./install.sh` links these into `~/.config`, keeping whatever was there as `*.before-dotfiles`:
`hypr`, `foot`, `fastfetch`, and fish's `config.fish` and greeting. Then log out and in.
Settings for one computer only can go in `~/.config/fish/local.fish`.
`./install.sh --undo` goes back. If the desktop won't start, press `CTRL+ALT+F3`, log in and run the undo there.
Don't run `caelestia update` while it's installed: it would write into this repo.

## Needs
Hyprland, Quickshell, matugen, cliphist, wl-clipboard, libqalculate, brightnessctl, hyprlock, hypridle, uwsm,
grim, slurp, swappy, jq, gpu-screen-recorder, hyprpicker, wtype, polkit-gnome, gnome-keyring, trash-cli,
and the fonts Google Sans Flex, JetBrainsMono Nerd Font and Material Symbols Rounded
(any font works in Settings > Look). `try.sh` also expects Caelestia to be installed.
