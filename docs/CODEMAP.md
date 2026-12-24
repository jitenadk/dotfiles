# Where is the code?

This is the map: for everything you see on screen, the file that draws it, and the name
inside that file to look for. Paths are from the top of the repo (`~/dotfiles`).

## The fastest way to find anything
Search for the words you see on screen. Every label is written in the file that shows it:

```sh
cd ~/dotfiles
grep -rn "Do not disturb" shell/     # which files show that text
grep -rn "SUPER + N" hypr/           # which file sets that key
grep -rn "Config.bar.thickness" shell/   # who uses a setting
```

The result is `file:line: the line`, so you know exactly where to open the file.
In VS Code or Codium, `Ctrl+Shift+F` does the same search, and `Ctrl+P` opens a file by name.

## The screen, and the file behind each part

```
 ┌ start island ───────────┐        ┌ middle island ┐         ┌ end island ──────────────────┐
 │ ● ● ② ● ●  Firefox      │        │ 17:03  Mon 21 │         │ ◔ ◑  wifi bt vol bat  ▯  ⏻  │
 └─────────────────────────┘        └───────────────┘         └──────────────────────────────┘
   Launcher Workspaces ActiveWindow    Clock  Media             Tray SysMon Status Sidebar Session
                                        │                                 │
                     SUPER+Space: launcher, dashboard,          SUPER+A: control center,
                     settings and keys grow out of it           power menu grow out of it

   MONDAY
   17:03                         <- the home clock and wallpaper: shell/panels/Background.qml
   21 December 2026
                                                      popups ┐  shell/panels/NotificationPopups.qml
                                                 side panel ┘  shell/panels/SidePanel.qml (SUPER+N)
```

### The bar
| What you see | File | Look for |
|---|---|---|
| The three floating islands | `shell/components/Island.qml` | `pad` (space inside), the `Glass` it draws, `tuck` (hiding) |
| Which widgets are on each island, and their order | `~/.config/myshell/settings.json` | `bar.start`, `bar.center`, `bar.end` (or Settings > Widgets) |
| Height of the islands, gap to the screen edge, which edge | `~/.config/myshell/settings.json` | `bar.thickness`, `bar.gap`, `bar.position` (or Settings > Bar) |
| The glass surface and its lit edge | `shell/components/Glass.qml` | `fill`, `border`, the `Gradient`, the `RectangularShadow` |
| The leaf shape (two round corners, two tight) | `shell/config/Theme.qml` | `function corner()`; `shell/components/Shaped.qml` uses it |
| One widget (a clock, an icon...) | `shell/widgets/<Name>.qml` | one file per widget, the name is the file name |
| Clock format | `shell/widgets/Clock.qml` | `Qt.formatDateTime(...)`: `"HH:mm"`, `"ddd d"` |
| Workspace dots, numbers and the moving blob | `shell/widgets/Workspaces.qml` | `cell` (size of one), `head`/`tail` (the blob's ends), `id: slot` (one workspace) |
| The status icons (Wi-Fi, Bluetooth, sound, battery) | `shell/widgets/Status.qml` | one `Entry { }` per icon |
| The card that shows when you point at a widget | `shell/cards/<Name>Card.qml` | a widget picks its card with `tipCard:` (or `tip: "text"`) |
| How the hover card moves and when it shows | `shell/panels/HoverCard.qml`, `shell/services/Hover.qml` | `delay` is in Settings > Panels |
| The level strip when volume or brightness changes | `shell/panels/OsdPeek.qml`, `shell/services/Osd.qml` | `hide` timer (1600 ms) |
| Windows not covering the bar | `shell/panels/ReservedSpace.qml` | |

### The panels
Every panel grows out of an island. Which island and how big is set in one place:
`shell/panels/ShellWindow.qml`, in the `panels:` list of each `Island`.

| Panel | Opens with | File | Grows from |
|---|---|---|---|
| Launcher (apps, `/` command palette, `;` clipboard, `=` maths, `:` emoji, `#` windows, `?` web) | `SUPER+Space` | `shell/panels/AppLauncher.qml` | middle island |
| Dashboard (calendar, weather, music, health) | `SUPER+SHIFT+A`, click the clock | `shell/panels/Dashboard.qml` | middle island |
| Settings | `SUPER+K` | `shell/panels/Settings.qml` | middle island |
| Key list | `SUPER+/` | `shell/panels/KeysPanel.qml` | middle island |
| Wallpaper picker | `SUPER+SHIFT+W`, click the Wallpaper widget | `shell/panels/WallpaperPicker.qml` (the list of pictures: `shell/services/Wallpapers.qml`) | middle island |
| Control center | `SUPER+A`, click the status icons | `shell/panels/ControlCenter.qml` | end island |
| ... its Wi-Fi, Bluetooth and sound pages | the arrows in the control center | `shell/panels/WifiMenu.qml`, `BluetoothMenu.qml`, `AudioMenu.qml` | |
| Power menu | `SUPER+Esc`, the power button | `shell/panels/SessionMenu.qml` | end island |
| Side panel (inbox, notes, focus timer, system) | `SUPER+N` (opens on the inbox) | `shell/panels/SidePanel.qml` | the screen's side |
| Notification popups | an app sends one | `shell/panels/NotificationPopups.qml`, one card is `NotificationCard.qml` | the corner in Settings > Panels |
| Lock screen | `SUPER+L` | `shell/panels/LockSurface.qml` (looks), `Lock.qml` (password) | the whole screen |
| Desktop: wallpaper and home clock | always | `shell/panels/Background.qml` | behind everything |

### Inside the launcher (`shell/panels/AppLauncher.qml`)
| What | Look for |
|---|---|
| The command palette (`/`) | `const cmds = [` — one line per command: `group` (its heading), `name`, `hint`, `icon`, `run` |
| The headings between groups | `id: heading` in the `delegate` |
| How apps are found and ranked | `function score` |
| The symbol chips at the bottom | `model: [["/", "commands"], ...` |
| Its size | Settings > Panels, or `launcher.width` / `launcher.height` in `settings.json` |

### Inside the control center (`shell/panels/ControlCenter.qml`)
| What | Look for |
|---|---|
| The toggle buttons (Wi-Fi, Bluetooth, Quiet, Night light...) | `Toggle {` and `MenuToggle {` lines |
| The sliders (volume, brightness, microphone, warmth) | `Slider {` lines |
| The round quick-action buttons | `Action {` lines: `icon` and `run` |
| What the toggles actually do | `shell/services/Toggles.qml` |

## How a key press reaches the screen
Following one key through the files shows how everything connects. `SUPER+Space`:

1. `hypr/shellbinds.lua`: `bind("SUPER + Space", shell("launcher"), ...)` tells Hyprland to send
   the name `launcher` to the shell.
2. `shell/services/Shortcuts.qml`: `Key { name: "launcher"; onPressed: Panels.toggle("launcher") }`
   receives it.
3. `shell/services/Panels.qml` remembers that `launcher` is open.
4. `shell/panels/ShellWindow.qml`: the middle island sees it in its `want:` list and finds
   `launcher` in its `panels:` list (size and which file).
5. `shell/components/Island.qml` stretches the island into that size, and shows
   `shell/panels/AppLauncher.qml` inside.

A click works the same from step 3: a widget calls `Panels.toggle("launcher")`.
A terminal command too: `qs -p ~/dotfiles/shell ipc call panel toggle launcher`.

## How the parts depend on each other
```
settings.json <-> config/Config.qml  --+
themes/*.json  -> config/Theme.qml   --+--> components/ --> widgets/  (on the bar)
the computer   -> services/          --+                --> cards/    (hover cards)
                                                         --> panels/   (everything that opens)
```
- **Config** is your choices, **Theme** your colours and sizes, **services** what the computer is doing.
- **components** are the building blocks (Button, Glass, Slider...). Change one and every place using it changes.
- **widgets**, **cards** and **panels** only show things and call functions on the services.
- A line like `text: Audio.volume` updates by itself whenever the volume changes.

## Hyprland files (`hypr/`)
| File | What it is | Look for |
|---|---|---|
| `hyprland.lua` | The starting point; loads the others in order | `require(...)` |
| `settings.lua` | **The values you'll change most**: apps, gaps, rounding, blur, keyboard, cursor | every line is one setting |
| `keybinds.lua` | Keys for apps, windows, workspaces, hidden workspaces | `section("Windows")`, then `bind(...)` lines |
| `shellbinds.lua` | Keys that use the shell: panels, sound, brightness, music, screenshots, lock | `section(...)`, `shell("name")` |
| `bindtools.lua` | How `bind()` and `section()` work; you don't need to change it | |
| `rules.lua` | Which windows float or open on a hidden workspace, and the blur behind the shell | `hl.window_rule`, `hl.layer_rule` |
| `look.lua` | Window borders, shadows and animations | `animations` |
| `gaps.lua` | Window gaps: small next to the bar, none in game mode. The shell runs it (`shell/services/Gaps.qml`) | `bar_gap` in `settings.lua` |
| `input.lua` | Keyboard layout, touchpad, mouse | |
| `env.lua` | Environment variables (cursor, toolkit themes) | |
| `autostart.lua` | Programs started at login, the shell among them | the list of commands |
| `hyprlock.conf`, `hypridle.conf` | The spare lock screen, and when to lock and sleep | |
| `scripts/screenshot.sh`, `scripts/record.sh` | Screenshots and recording | `case "$1"` |

## Other files
| Path | What it is |
|---|---|
| `shell/shell.qml` | The shell's starting point: makes the windows for each screen, starts the services |
| `~/.config/myshell/settings.json` | Your settings (not in the repo). Edit and save, and the shell changes at once. The defaults are in `shell/config/Config.qml` |
| `shell/themes/*.json` | One colour scheme per file |
| `shell/data/emoji.tsv` | The emoji the launcher searches |
| `foot/foot.ini` | The terminal |
| `fish/config.fish`, `fish/functions/` | The fish shell: abbreviations, the greeting |
| `fastfetch/config.jsonc` | The system summary shown in a new terminal |
| `try.sh` | Try the shell inside your current session |
| `install.sh` | Link everything into `~/.config` for good (`--undo` goes back) |
| `~/.local/state/myshell/` | Not in the repo: your notes (`notes.md`), to-do list (`todo.json`) and the terminal colours |

## Every shell file
The first comment in each file says what it is; this list is those comments.

### shell/widgets/

| File | What it is |
|---|---|
| `ActiveWindow.qml` | The title of the focused window. Point at it for the whole title and the app. |
| `Battery.qml` | Battery level, red when low. Hidden on computers without a battery. |
| `Bluetooth.qml` | Bluetooth. Click for the device list, right click to turn it on or off. |
| `Brightness.qml` | Screen brightness. Scroll to change, click for the control center. Hidden on computers without a backlight (most desktops). |
| `Clipboard.qml` | Clipboard history |
| `Clock.qml` | Time and date. Click for the dashboard. |
| `ColorPicker.qml` | Pick a colour from the screen; its hex code is copied |
| `Dnd.qml` | Do not disturb |
| `HideBar.qml` | Slides the bar away; Super + Shift + B brings it back |
| `KeepAwake.qml` | Click to keep the screen from locking or turning off |
| `Keyboard.qml` | The keyboard layout, like "US". Click for the next layout. |
| `KeysHelp.qml` | Shows every key |
| `Launcher.qml` | Opens the launcher. A small accent dot that turns into a ring while it's open. |
| `Media.qml` | What's playing. Click: play/pause. Right click: next. Hidden when nothing plays. |
| `NetSpeed.qml` | Download and upload speed |
| `Network.qml` | Wi-Fi or wired. Click for the network list. |
| `NightLight.qml` | Warm screen at night. Scroll to change how warm. |
| `Notifications.qml` | A bell with the number of notifications. Right click toggles do not disturb. |
| `PowerProfile.qml` | The power profile in use. Click opens the control center to pick one, scroll steps through them, right click goes back to auto. Hidden without a power profiles service. |
| `Recording.qml` | Shows while recording. Click to stop. |
| `Screenshot.qml` | Click: screenshot of an area. Right click: the whole screen. |
| `Separator.qml` | A short line between widgets |
| `Session.qml` | The power button: opens the power menu (log out, sleep, restart, shut down). |
| `Sidebar.qml` | Opens the side panel. A dot shows when there are notifications. |
| `Spacer.qml` | Empty space between widgets |
| `Status.qml` | Network, Bluetooth, volume and battery. Click an icon for its menu; scroll on the speaker for volume, on the battery for brightness. |
| `SysMon.qml` | CPU and memory rings. Point at it for graphs and the busiest programs. |
| `Temperature.qml` | CPU temperature. Turns red when it's hot. |
| `Timer.qml` | The focus timer, while it runs. Click to pause, right click for the side panel. |
| `Tray.qml` | Icons of running apps (the system tray). Click to open the app, right click for its menu. |
| `Volume.qml` | Scroll to change, click to mute, right click for the sound menu |
| `Wallpaper.qml` | Wallpapers: click for the picker, right click for a random one, scroll for the next or last. |
| `Weather.qml` | Current temperature. Click for the dashboard. |
| `Workspaces.qml` | Dots (or numbers) for workspaces. Point at one to see its windows. The bright blob stretches as it moves to the one you're on: its front edge leads and the back edge catches up. |

### shell/cards/

| File | What it is |
|---|---|
| `ClockCard.qml` | Pointing at the clock: seconds, the full date, and the month |
| `InboxCard.qml` | Pointing at the bell: the newest few notifications |
| `MediaCard.qml` | Pointing at the music: cover, where it is in the song, and the buttons |
| `StatusCard.qml` | Pointing at the status icons: network, Bluetooth, sound and battery in words |
| `SystemCard.qml` | Pointing at the system rings: CPU and memory graphs, temperature, disk, network speed |
| `WeatherCard.qml` | Pointing at the weather: now and the next days |
| `WindowCard.qml` | Pointing at the window title: the whole title and what the window is |

### shell/panels/

| File | What it is |
|---|---|
| `AppLauncher.qml` | Type to find apps. "/" the command palette ";" clipboard "=" calculator ":" emoji "#" open windows "?" web search |
| `AudioMenu.qml` | Choose speakers and microphone, and set each app's volume |
| `Background.qml` | The desktop: wallpaper and the home clock. How a new wallpaper comes in (grow, fade, slide) is the `reveal` animation and `component Paper` |
| `BluetoothMenu.qml` | The control center's Bluetooth page: turn it on or off, pair, connect and forget devices. |
| `ControlCenter.qml` | The control center (SUPER+A, or click the status icons): toggles, sliders, quick actions, music and notifications. It also shows the Wi-Fi, Bluetooth and sound pages (Panels.query picks one). |
| `Dashboard.qml` | Drops from the top: time and weather, calendar, music, and the computer's health |
| `HoverCard.qml` | One glass card that follows the mouse along the bar: it glides from widget to widget instead of popping up a new tip each time. |
| `KeysPanel.qml` | Every key Hyprland has, with what it does, under headings. Read live, so it is always right. The text comes from hypr/keybinds.lua and hypr/shellbinds.lua as "Heading · text"; a ★ (a * in the Lua file) also lists the key under "Most used" at the top. Type to search. |
| `Lock.qml` | The lock screen. One surface per monitor; they share one password check. |
| `LockSurface.qml` | What one monitor shows while locked: wallpaper, time and date, password box |
| `MenuPage.qml` | A control center page: back arrow, title, on/off switch, then a list |
| `NotificationCard.qml` | One notification: icon or picture, app, title, text and its buttons. Click to dismiss. Used by the popups and the side panel. |
| `NotificationPopups.qml` | New notifications slide in from the side and wait; hovering pauses them |
| `OsdPeek.qml` | What the middle island shows when volume or brightness changes (when: services/Osd.qml). Point at it to keep it; scroll or click on the bar to change the level, click the icon to mute. |
| `ReservedSpace.qml` | Invisible strips that keep windows from covering the bar. A hidden bar keeps no space, so windows grow into it. |
| `SessionMenu.qml` | Log out, reboot and shut down ask for a second click |
| `Settings.qml` | Edits Config directly. Changes apply at once and are saved to settings.json. |
| `ShellWindow.qml` | One transparent window per screen: the three islands, their panels and popups. Which island opens which panel, and how big, is set below. |
| `SidePanel.qml` | Slides in from the side of the screen: notifications, notes, the focus timer and the computer. Tabs: inbox, notes, focus, system (Panels.open("sidebar", tab)). |
| `WallpaperPicker.qml` | The wallpaper picker (SUPER+SHIFT+W): a strip of pictures from Config.wallpaper.folder. ← → (or scroll) to look, Enter or a click to set it, type to search by file name. The strip goes round: past the last picture comes the first again. |
| `WifiMenu.qml` | The control center's Wi-Fi page: turn it on or off, the networks around, and joining one. |

### shell/components/

| File | What it is |
|---|---|
| `Button.qml` | A rounded clickable area. Put anything inside, or just set icon/text. |
| `Calendar.qml` | A month grid, weeks starting on Monday. Arrows change the month. |
| `Glass.qml` | The see-through, lit-edge surface that islands, panels and popups are made of |
| `Graph.qml` | A small filled line graph of values from 0 to 1, newest on the right |
| `HoverTip.qml` | Put inside a bar widget: pointing at the widget shows a card under it. Set card (any component) for details, or just text for a short tip. |
| `Icon.qml` | An icon from the Material Symbols font: text is the icon's name, like "wifi". Names: https://fonts.google.com/icons |
| `InfoRow.qml` | icon label ................ value (used in hover cards and the side panel) |
| `Island.qml` | One floating island of the bar. It holds widgets, and can stretch into a panel (open) or into a wider strip for a moment (peek, used for volume). It places itself: align = start, center or end along the bar's edge. |
| `Keycap.qml` | One key, drawn like a keyboard key |
| `Label.qml` | Text in the shell's font, size and colour. Use it instead of Text. |
| `ListRow.qml` | One entry in a menu list: icon, title, subtitle, and buttons on the right |
| `Pill.qml` | Capsule that groups things on the bar and follows the bar's direction. |
| `Ring.qml` | A progress ring. value from 0 to 1 fills it clockwise from the top. |
| `Shaped.qml` | A rectangle in the shell's shape (Theme.shape): set radius, the corners follow. flip mirrors the shape left to right, for things on the other side of the screen. |
| `Slider.qml` | A rounded bar you drag or scroll. The filled part follows smoothly. |

### shell/services/

| File | What it is |
|---|---|
| `Audio.qml` | Speakers and microphone: volume, mute, and the steps the keys and scrolling use. |
| `Battery.qml` | Warns once at each level in Config.battery.warnAt while on battery |
| `Brightness.qml` | Screen brightness through brightnessctl, and the steps the keys and scrolling use. |
| `Focus.qml` | The focus timer: counts down, then sends a notification. Kept while the shell runs. |
| `Gaps.qml` | Window gaps: runs hypr/gaps.lua with where the bar is, whether it is hidden, and game mode. |
| `Hover.qml` | The hover card: which bar widget the mouse is on, and what card it shows. Widgets ask for one with components/HoverTip.qml; panels/HoverCard.qml draws it. |
| `Idle.qml` | Lock and turn the screen off after a while without input (Settings > System). Keep awake, and apps playing video, hold both off. |
| `Ipc.qml` | Commands for the terminal, scripts and keybinds: qs -p ~/dotfiles/shell ipc call <target> <function> List them all: qs -p ~/dotfiles/shell ipc show |
| `LockState.qml` | Whether the screen is locked (kept across shell restarts), and whether the lock screen is really up. Set locked = true to lock; panels/Lock.qml does the rest. |
| `Logind.qml` | Locks before the computer sleeps (holds a delay sleep inhibitor, lets go once the lock is up), on `loginctl lock-session`, and again after a crash while locked (logind's LockedHint). |
| `Net.qml` | Wi-Fi, wired and Bluetooth state, plus the lists the menus show |
| `Notes.qml` | The side panel's notes, kept in ~/.local/state/myshell/notes.md |
| `Todo.qml` | The side panel's to-do list, kept in ~/.local/state/myshell/todo.json, and where the Notes tab is split. An unreadable file is kept as todo.json.bad. |
| `Notifs.qml` | Receives notifications from apps. popups: the ones on screen now. all: every one kept. |
| `Osd.qml` | Volume or brightness just changed: the middle island shows it for a moment. While the pointer is on it, it stays, and you can scroll or click to change it. Turn it off in Settings > System (controls.osd). |
| `Panels.qml` | Which panel is open, and on which screen. Only one is open at a time. |
| `Player.qml` | The music or video app playing now (any app that supports MPRIS), with its title and artist. |
| `Power.qml` | Power profiles, through power-profiles-daemon or tuned-ppd: only the ones the computer has (`choices`), the firmware's own mode (`firmware`), why performance is held back (`degraded`); warns when a pick doesn't take. Auto (Config.power.auto) picks one by itself: on battery, or the battery low, saver; plugged in, balanced; game mode, or busy while plugged in, performance. |
| `Shortcuts.qml` | What Hyprland keybinds can trigger: hl.dsp.global("myshell:<name>"). The keys themselves are in hypr/shellbinds.lua (and hypr/keybinds.lua for the rest). |
| `SysInfo.qml` | CPU, memory, disk, temperature, network speed, uptime and the busiest programs. Reads /proc only while something on screen shows it (users > 0). |
| `Toggles.qml` | Quick settings that aren't saved: keep awake, game mode, recording. And the night light: hyprsunset, eased over hyprctl |
| `Wallpapers.qml` | The pictures in the wallpaper folder, and stepping through them |
| `Weather.qml` | Weather from Open-Meteo (free, no account). Only the city name you set is sent. |

### shell/config/

| File | What it is |
|---|---|
| `Config.qml` | Every setting and its default. Values live in settings.json, which is reloaded when you save it and written when you use the Settings panel. New setting = one new property here, then use it as Config.<group>.<name>. |
| `Theme.qml` | Colours from themes/<name>.json, or generated from the wallpaper by matugen. They blend over when they change, and also go to new foot terminals and Hyprland's window borders. |

