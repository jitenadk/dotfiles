# My dotfiles

A desktop shell written from scratch for Quickshell and Hyprland.

New here? Read [docs/GUIDE.md](docs/GUIDE.md): how the files fit together and how to add things.

## Try it
`./try.sh` swaps it in for Caelestia. Press Ctrl+C in that terminal to swap back.
While trying it, open panels from the bar: Caelestia's own keybinds won't work.

## Customize
| What | Where |
|---|---|
| Anything in the Settings panel | the gear in the control center, or `shell/settings.json` (applies on save) |
| Colours | copy a file in `shell/themes/`; it appears in Settings |
| A new bar widget | add `shell/widgets/Name.qml`, then add `Name` in Settings > Widgets |
| A new setting | add a property in `shell/config/Config.qml` |
| Panels | `shell/panels/`; `ShellWindow.qml` decides which edge each one opens from |

Smallest widget:

```qml
import qs.components
import qs.config

Button { icon: "favorite"; tint: Theme.accent; onClicked: console.log("hi") }
```

Icon names: https://fonts.google.com/icons

## Launcher
Type to find apps. `>` commands and themes, `;` clipboard, `=` calculator.

## Keybinds
    qs -p ~/dotfiles/shell ipc call panel toggle launcher   # or control, settings, session
    qs -p ~/dotfiles/shell ipc call brightness up           # or down

## Needs
Hyprland, Quickshell, matugen, cliphist, wl-clipboard, libqalculate, brightnessctl, hyprlock, uwsm,
and the fonts Rubik and Material Symbols Rounded. `try.sh` also expects Caelestia to be installed.
