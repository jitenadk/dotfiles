# Settings

Every setting the shell has, its default, and what it does.

## Three ways to change a setting
1. **The Settings panel** (`SUPER+K`, or the gear in the control center). Changes apply at once and are saved.
2. **`~/.config/myshell/settings.json`**. Edit and save; the shell picks it up at once. It is outside the
   repo, so it stays on this computer and is never pushed. The shell makes it the first time it runs. A setting you never
   changed may not be in the file yet: add it in its group, like `"bar": { "thickness": 44 }`.
3. **From a terminal**, for a few of them: `qs -p ~/dotfiles/shell ipc call theme set nord`,
   `... ipc call bar position left` (all commands: [FEATURES.md](FEATURES.md#terminal-commands)).

If `settings.json` has a mistake (a missing comma), the shell keeps the last good settings and
prints the error in the `./try.sh` terminal.

## Add a setting of your own
Every setting is one line in `shell/config/Config.qml`, inside its group:

```qml
property JsonObject bar: JsonObject {
    property int thickness: 40          // how tall the islands are
    property bool myThing: true         // <- a new one
```

Use it anywhere as `Config.bar.myThing`. To show it in the Settings panel, copy a
`Switch { }`, `Range { }`, `Choice { }` or `Field { }` line in `shell/panels/Settings.qml`
onto the page you want. The tables below are made from the comments in `Config.qml`,
so a comment after the line documents it.

## Hyprland's settings
Window gaps, rounding, borders, blur, the keyboard layout, the touchpad, the cursor and the
apps the keys open are not here: they are in `hypr/settings.lua`, one per line. Save it and
Hyprland reloads.

# All shell settings

## `appearance`
In the panel: Settings > Look

| Setting | Default | What it does |
|---|---|---|
| `theme` | `"mocha"` | A file in themes/, or "wallpaper" |
| `font` | `"Google Sans Flex"` | Any installed font |
| `fontSize` | `13` | Pixels; everything else scales from it |
| `rounding` | `16` | Corner radius of islands, panels and buttons |
| `opacity` | `1.0` | Glass thickness, 0.5 (clear) to 1.3 (solid) |
| `animationSpeed` | `1.0` | 0 = off, 2 = twice as fast |
| `clock24` | `true` | False = 3:04 PM |
| `shape` | `"leaf"` | Leaf (two round corners, two tight), round, square |
| `motion` | `"bouncy"` | Bouncy (springs past and settles) or calm |
| `shadows` | `true` | Soft shadows under islands and panels |
| `dim` | `0.25` | How much big panels darken the screen, 0 to 0.6 |
| `borders` | `true` | Window borders take the theme's accent |

## `bar`
In the panel: Settings > Bar (the lists: Widgets)

| Setting | Default | What it does |
|---|---|---|
| `position` | `"top"` | Top, bottom, left, right |
| `thickness` | `40` | How tall the islands are |
| `gap` | `8` | Space between the islands and the screen edge |
| `workspaces` | `5` | Dots shown at once (1-5, then 6-10...) |
| `workspaceStyle` | `"dots"` | Dots or numbers |
| `showDate` | `true` | The date next to the bar's clock |
| `seconds` | `false` | Seconds on the bar's clock |
| `start` | `["Launcher", "Workspaces", "ActiveWindow"]` | First island. Each list is one island. Names are files in widgets/ |
| `center` | `["Clock", "Media"]` | Middle island |
| `end` | `["Tray", "Recording", "Timer", "SysMon", "Status", "Sidebar", "Session"]` | Last island |

## `wallpaper`
In the panel: Settings > Desktop

| Setting | Default | What it does |
|---|---|---|
| `enabled` | `true` | Draw the wallpaper (off: another program draws it) |
| `path` | `""` | The picture now |
| `folder` | `"~/Pictures/Wallpapers"` | Where next/random wallpaper picks from |
| `clock` | `true` | A clock on the desktop |
| `transition` | `"grow"` | How a new one comes in: grow (a circle from the middle), fade, slide |

## `notifications`
In the panel: Settings > Panels

| Setting | Default | What it does |
|---|---|---|
| `doNotDisturb` | `false` | No popups (they still go to the inbox) |
| `timeout` | `5000` | Ms a popup stays |
| `position` | `"top-right"` | Top-right, top-left, bottom-right, bottom-left |
| `max` | `4` | Popups shown at once |

## `apps`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `terminal` | `"foot"` | For apps that run in a terminal |

## `weather`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `city` | `""` | Empty = no weather |
| `units` | `"celsius"` | Or fahrenheit |

## `nightLight`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `enabled` | `false` | Warm screen colours |
| `temperature` | `4000` | Kelvin, 2500 to 6000; lower is warmer |
| `fade` | `800` | Ms to ease from one warmth to the next |

## `battery`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `warnings` | `true` | A notification when the battery runs low |
| `warnAt` | `[20, 10, 5]` | Percent levels that warn |

## `hover`
In the panel: Settings > Panels

| Setting | Default | What it does |
|---|---|---|
| `enabled` | `true` | Details when you point at a bar widget |
| `delay` | `350` | Ms before it shows |

## `sidebar`
In the panel: Settings > Panels

| Setting | Default | What it does |
|---|---|---|
| `side` | `"right"` | Left or right |
| `width` | `420` | Pixels |

## `launcher`
In the panel: Settings > Panels

| Setting | Default | What it does |
|---|---|---|
| `width` | `660` | Pixels |
| `height` | `540` | Pixels |
| `hints` | `true` | The symbol chips at the bottom |

## `desktop`
In the panel: Settings > Desktop

| Setting | Default | What it does |
|---|---|---|
| `clockPosition` | `"bottom-left"` | Bottom-left, bottom-right, top-left, center |
| `clockSize` | `150` | Pixels, the size of the digits |
| `dim` | `0` | Darkens the wallpaper, 0 to 0.7 |
| `details` | `true` | Weather and music under the clock |

## `idle`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `lockAfter` | `0` | Minutes, 0 = never |
| `screenOffAfter` | `0` | Minutes, 0 = never |

## `timer`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `minutes` | `25` | Focus timer length |

## `controls`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `volumeStep` | `5` | Percent per key press or scroll |
| `brightnessStep` | `5` | Percent per key press or scroll |
| `osd` | `true` | Show the level in the middle island when it changes |

## `power`
In the panel: Settings > System (and the control center's power row)

| Setting | Default | What it does |
|---|---|---|
| `auto` | `true` | Pick the power profile by itself (services/Power.qml) |
| `lowAt` | `20` | Percent: at or below this on battery, always saver |
| `busyAt` | `75` | Percent CPU that counts as busy (plugged in: performance) |
| `busyFor` | `20` | Seconds it must stay busy first |

## `gameMode`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `quiet` | `true` | Do not disturb while it's on |
| `performance` | `true` | The performance power profile (when auto is on) |
| `auto` | `true` | Turn on by itself while a game asks gamemode (gamemoderun, Steam...) |
| `pause` | `["baloo_file", "baloo_file_extractor", "localsearch-3", "tracker-miner-fs-3"]` | Programs to pause (stop) while it's on, then carry on after. Only your own. |

## `keys`
In the panel: Settings > Keys

| Setting | Default | What it does |
|---|---|---|
| `all` | `true` | Load every key in hypr/keybinds.lua, not only the shell's (hypr/shellbinds.lua). Matters while Hyprland runs another setup's config, like Caelestia's. |

## `session`
In the panel: Settings > System

| Setting | Default | What it does |
|---|---|---|
| `logout` | `"uwsm stop"` | Log out. Commands the power menu runs |
| `suspend` | `"systemctl suspend"` | Sleep |
| `reboot` | `"systemctl reboot"` | Restart |
| `shutdown` | `"systemctl poweroff"` | Shut down |
