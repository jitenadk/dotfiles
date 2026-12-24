# Features

Everything the shell does, and how to use it. The file behind each part is in
[CODEMAP.md](CODEMAP.md), every key in [KEYS.md](KEYS.md), every setting in [SETTINGS.md](SETTINGS.md).

## The bar
Three glass **islands** float along one edge of the screen (top by default; Settings > Bar
moves them to any edge). Each has the same **leaf** shape: two round corners and two tight
ones, mirrored on the right-hand island. Settings > Look changes the shape to Round or Square.

- **The first island**: the launcher button, workspaces, the window title.
- **The middle island**: the clock and what's playing. The launcher, dashboard, settings and
  key list grow out of it. When volume or brightness changes, it widens into a level strip for a moment.
- **The last island**: tray, recording, timer, system rings, status icons, side panel, power.
  The control center and power menu grow out of it.

`SUPER+SHIFT+B` slides the bar off the screen and back. Panels still open with their keys.

### Widgets
Add, remove and reorder them in Settings > Widgets, or in `settings.json` (`bar.start`, `bar.center`, `bar.end`).
Pointing at any of them shows a hover card with more (see below).

| Widget | Shows | Click | Right click | Scroll |
|---|---|---|---|---|
| ActiveWindow | the focused window's title | | | |
| Battery | battery level, red when low (hidden without a battery) | | | |
| Bluetooth | Bluetooth state | device list | on / off | |
| Brightness | screen brightness (hidden without a backlight) | control center | | brightness |
| Clipboard | a clipboard icon | clipboard history | | |
| Clock | time and date | dashboard | | |
| ColorPicker | a dropper | pick a colour; its code is copied | | |
| Dnd | do not disturb | on / off | | |
| HideBar | an arrow | hide the bar | | |
| KeepAwake | a cup | keep the screen on | | |
| Keyboard | the layout, like US | next layout | | |
| KeysHelp | a keyboard | the key list | | |
| Launcher | a dot that becomes a ring while open | launcher | | |
| Media | the song (hidden when nothing plays) | play / pause | next | |
| NetSpeed | download and upload speed | | | |
| Network | Wi-Fi or wired | network list | | |
| NightLight | a moon | on / off (eases in and out) | | warmth, smoothly |
| Notifications | a bell with the count | side panel | do not disturb | |
| PowerProfile | saver, balanced or performance | next profile (auto off) | back to auto | |
| Recording | shows while recording | stop | | |
| Screenshot | a camera | screenshot an area | the whole screen | |
| Separator | a short line | | | |
| Session | the power button | power menu | | |
| Sidebar | a panel icon, with a dot for notifications | side panel | | |
| Spacer | empty space | | | |
| Status | network, Bluetooth, sound, battery together | that icon's menu; the speaker mutes | | on the speaker: volume; on the battery: brightness |
| SysMon | CPU and memory rings | side panel, system tab | | |
| Temperature | CPU temperature, red when hot | | | |
| Timer | the focus timer, while it runs | pause / go on | side panel, focus tab | |
| Tray | icons of running apps | open the app | its menu | |
| Volume | volume | mute | sound menu | volume |
| Wallpaper | a picture icon | the wallpaper picker | a random one | next / last wallpaper |
| Weather | the temperature | dashboard | | |
| Workspaces | dots or numbers; the bright blob stretches to the one you're on | go there | | next / previous |

### Hover cards
Point at a widget and, after a moment (Settings > Panels > hover delay), a glass card shows under it.
Moving along the bar, the same card glides to the next widget and changes what it shows.

| Point at | The card shows |
|---|---|
| Clock | seconds, the full date, the week number and the month |
| Workspaces | the windows on that workspace |
| Window title | the whole title and the app |
| Media | the cover, where it is in the song, and the buttons |
| Weather | now and the next days |
| System rings | CPU and memory graphs, temperature, disk, network speed |
| Status | Wi-Fi, Bluetooth, sound and battery in words, with time left on battery |
| Notifications | the newest few |
| Other widgets | a short tip, often with the key that does the same |

Turn them off in Settings > Panels.

## Volume and brightness
Every way of changing them moves by one **step** (5% by default; Settings > System).

| Do this | Volume | Brightness |
|---|---|---|
| Keys | `SUPER+]` / `SUPER+[`, or the volume keys | `SUPER+SHIFT+]` / `SUPER+SHIFT+[`, or the brightness keys |
| Mute | `SUPER+SHIFT+M`, the mute key, or click the speaker | |
| Scroll | on the speaker in Status, or the Volume widget | on the battery in Status, or the Brightness widget |
| Sliders | control center, Settings > System | control center, Settings > System |
| Terminal | `qs -p ~/dotfiles/shell ipc call volume set 40` | `... ipc call brightness set 70` |

When either changes, the middle island shows the **level strip**. Point at it and it stays:
scroll on it, click or drag along it to set the level, click the icon to mute. Settings > System
turns the strip off. Each app's volume, and which speakers or microphone, is in the control
center's sound page (the tune button next to the volume slider).

## Launcher (`SUPER+Space`)
Type to find apps; `↑` `↓` or `Tab` to move, `Enter` to open, `Esc` to close.
A symbol at the start switches what it searches:

| Type | Searches | Its own key |
|---|---|---|
| (nothing) | apps, by name, description and keywords | `SUPER+Space` |
| `/` | the command palette: every command, under headings (below) | `SUPER+SHIFT+Space` |
| `;` | clipboard history; Enter copies it again | `SUPER+V` |
| `=` | calculator, like `=12*7` or `=5 km to mi`; Enter copies the answer | |
| `:` | emoji; Enter types it where you were, and copies it | `SUPER+.` |
| `#` | open windows; Enter goes to it | `SUPER+Tab` |
| `?` | the web (DuckDuckGo) in your browser | |

While it's open, another mode's key switches to it, and the same key again closes it.

### The command palette (`/`)
Every command, in groups. Typing after the `/` searches the names, the hints and the group
names, so `/wall` shows the Wallpaper group and `/tools` the Tools group.

| Group | Commands |
|---|---|
| Panels | Settings, Control center, Side panel, Notes, Keys, Power menu |
| Wallpaper | Wallpaper (the picker), random |
| Themes | wallpaper, and every file in `shell/themes/` |
| Session | Lock, Restart the shell |

Themes keep the palette open, so you can try another. More commands (Dashboard, the launcher's
modes, tools, switches) are in the file, turned off with `//` in front: delete the `//` to bring one back.
Add your own command in `shell/panels/AppLauncher.qml` (`const cmds = [`):
[GUIDE.md](GUIDE.md#add-a-command-to-the-launcher)

## Control center (`SUPER+A`)
Opens from the last island:
- **Toggles**: Wi-Fi and Bluetooth (the arrow opens their lists), microphone, quiet (do not
  disturb), night light, keep awake, game mode, hide the bar.
- **Power**: Auto, Saver, Balanced, Performance, and why it is on the one it is ([below](#power-profiles)).
- **Sliders**: volume, brightness. The microphone level shows while the microphone is on, and
  the night-light warmth while the night light is on.
- **Quick actions**: screenshot an area, record, pick a colour, the wallpaper picker, side panel, key list, lock.
- **Music**, and the latest **notifications** with Clear.
- **Pages**: Wi-Fi (join a network, with a password box), Bluetooth (pair, connect, forget),
  sound (speakers, microphone, each app's volume).

Bluetooth: if the radio is switched off at the hardware level (rfkill "soft blocked", which an
airplane key leaves behind), turning it on unblocks it first.

## Notifications (`SUPER+N`)
Opens the side panel on its inbox: every notification, grouped by app.

## Power profiles
The control center's power row, the PowerProfile widget on the bar, or Settings > System.
On the bar: click to open the control center and pick one, scroll to step through them,
right click for auto.

What's offered comes from the computer, through power-profiles-daemon (or tuned-ppd), so it
works on any PC that runs one of them. Every computer has Saver and Balanced; Performance shows
only where the CPU or firmware supports it (many desktops don't have it). Where there is no
such service, the row and the bar widget are hidden. Next to the profile, the control center shows
the **firmware's own mode** (`/sys/firmware/acpi/platform_profile`, for example `low-power`,
`balanced`, `performance`), the one a laptop's mode light follows. It also shows why performance
is held back, if it is (too hot, or the laptop is on a lap). If a profile you pick doesn't take,
a notification says so. A change made elsewhere (`powerprofilesctl`, a laptop's own mode key)
shows at once.

| Profile | When auto picks it |
|---|---|
| **Saver** | on battery, and always when the battery is at or below 20% (`power.lowAt`) |
| **Balanced** | plugged in |
| **Performance** | game mode is on (unless the battery is low), or plugged in and the CPU has been above 75% (`power.busyAt`) for 20 s (`power.busyFor`). It goes back after a calm minute |

Picking a profile by hand turns auto off; **Auto** turns it on again. The profiles come from
power-profiles-daemon: check with `powerprofilesctl`. From a script: `ipc call power get`, `list`
(the profiles this computer has), `firmware`, `set saver|balanced|performance`, `auto`.
Without performance, auto uses balanced where it would use performance.

## Game mode
The control center, or `qs -p ~/dotfiles/shell ipc call toggle gameMode`. While it's on:
- **Hyprland**: no animations, blur, shadows, rounding or gaps, and full-screen games go
  straight to the screen (direct scanout).
- **The shell**: no animations, no system polling (the SysMon numbers stop), do not disturb, and the
  screen won't lock or sleep.
- **Power**: performance (Settings > System can turn that part off).
- **Programs you list** (Settings > System > Game mode, `gameMode.pause`) are paused and carry on
  after. Out of the box that's only file indexers. Add others yourself, like `codium`; the shell
  never pauses your apps on its own, since you may want Discord or music while you play.

- **gamemode** (Feral's, `pacman -S gamemode lib32-gamemode`): the shell asks for it, so it sets
  the CPU, GPU and disk scheduling for games.

Turning it off puts everything back.

**By itself**: a game that asks gamemode turns game mode on, and 10 s after the last such game
quits, off again (Settings > System, "Turn on by itself", `gameMode.auto`). Games ask when you
start them with `gamemoderun`: in Steam, a game's Properties > Launch options:
`gamemoderun %command%`; Lutris and Heroic have a "Feral GameMode" switch. Turned on by hand,
it stays on until you turn it off.

## Dashboard (`SUPER+SHIFT+A`, or click the clock)
Time and weather, the month's calendar (arrows change the month), music, and the computer's health.

## Side panel (`SUPER+N`)
Slides in from the side (Settings > Panels: left or right, and its width). Four tabs:
- **Inbox**: notifications grouped by app. The × clears one app's, Clear all clears every one.
- **Notes**: a to-do list on top and your notes below. Drag the handle between them to give
  either more room (double-click it to reset). Both stay on this computer and save by themselves.
  - **To do**, saved to `~/.local/state/myshell/todo.json`: type a task and press Enter. Tick
    the circle when it's done: it moves under **Done** with a line through it, and the bar under
    the heading fills up. Click a task's text to change it (Enter keeps it, Esc undoes it, empty
    deletes it); point at it for the × to delete it. The ✓✓ button clears the done ones. A task
    older than an hour shows its age (3h, 2d).
    Keys: ↓ from the field goes into the list, ↑ ↓ move, Space ticks, Enter changes the text,
    Delete removes, ↑ at the top goes back to the field.
    From a script: `ipc call todo add "Buy milk"`, `list`, `done 2` (ticks the second),
    `clearDone`.
  - **Notes**, saved to `~/.local/state/myshell/notes.md`: plain text, saved as you type, and
    at once when the panel closes.
- **Focus**: a countdown timer (5 to 90 minutes). It notifies you when done, and shows on the bar while running.
  `SUPER+SHIFT+T` starts or pauses it.
- **System**: CPU and memory graphs, temperature, disk, network, uptime, and the busiest programs.

## Notifications
New ones slide in at a corner (Settings > Panels: which corner, how long, how many at once).
Pointing at one holds it. Click to dismiss. All of them stay in the inbox until cleared.
**Do not disturb** (`SUPER+SHIFT+N`) stops the popups; they still go to the inbox.
`SUPER+CTRL+N` clears them all.

## Key list (`SUPER+/`)
Every key Hyprland has, with what it does, under headings. **Most used** comes first.
Type to search by what it does (`screenshot`), by key (`super shift`), or by heading (`music`).
It reads Hyprland live, so it is always right. To mark a key as Most used, put a `*` in front of
its text in the Lua file.

## Settings (`SUPER+K`)
Seven pages: **Look** (theme, shape, font, glass, motion, shadows, dim), **Bar** (edge, size,
workspaces, clock), **Widgets** (what's on each island), **Desktop** (home clock, wallpaper),
**Panels** (launcher, side panel, hover cards, notifications), **System** (volume and brightness,
idle lock, night light, focus timer, weather, battery, programs), **Keys** (the key list, and
whether all our keys load). Every setting is also in `settings.json`: [SETTINGS.md](SETTINGS.md).

## Desktop
A large clock with the day and date sits in a corner (Settings > Desktop: where, how big, or
off), with the weather and the song under it.

## Wallpapers (`SUPER+SHIFT+W`)
The picker drops from the middle island with every picture in `~/Pictures/Wallpapers` (Settings >
Desktop changes the folder) in a strip. The chosen one sits in the middle, bigger; a tick marks
the one you have now.

| Do | How |
|---|---|
| Look through them | `←` `→` (or Tab), scroll, or point at one. It goes round: after the last comes the first |
| Set one | `Enter`, or click it. The picker stays open, so you can try a few |
| Find one | type part of its file name |
| A random one | the shuffle button |
| Change how it comes in | the button next to shuffle: **grow** (a soft circle opens from the middle), **fade**, **slide** |
| Close | `Esc`, or click outside |

Without the picker: `SUPER+ALT+W` is the next wallpaper, the shuffle button or `/` in the launcher a random one,
scrolling on the Wallpaper widget steps through them, and `/` in the launcher has "Wallpaper:
pick", "next" and "random". With the **wallpaper** theme, the colours follow the new picture.

## Themes
Settings > Look, or `/` in the launcher. **wallpaper** makes the colours from the current
wallpaper (with matugen), again each time the wallpaper changes; the others are files in
`shell/themes/`. Copy one to make your own. A new theme blends over in under a second.

The colours also go to:
- **Window borders**: Hyprland's active and inactive border, at once and after every reload
  (Settings > Look, "Window borders take the theme's colour"). Hyprland draws them only if the
  border size is above 0: `border` in `hypr/settings.lua`.
- **New foot terminals**, through `~/.local/state/myshell/foot-colors.ini`. This needs our
  `foot.ini` (`./install.sh`); under `./try.sh`, foot still uses your old config.

GTK and Qt apps keep their own theme.

## Night light
A warmer screen for the evening: the moon in the control center or on the bar, or Settings >
System. Scroll on the moon, or drag the slider under it in the control center, for how warm
(2500 K is warmest, 6000 K barely warm). Turning it on and off and changing the warmth ease
over 0.8 s (Settings > System, "Ease time").

It runs `hyprsunset` once for the whole session and sends it each new warmth over `hyprctl`;
off sends the plain colours back. If a hyprsunset is already running, the shell uses that one.
Check it by hand: `hyprctl hyprsunset temperature`.

## Lock screen (`SUPER+L`)
The wallpaper, softly blurred, with the time, the date, the battery and a password box. A wrong
password shakes the box. It checks your password the same way your login does (`/etc/pam.d/login`).
If the shell isn't running, `SUPER+L` opens hyprlock instead; `SUPER+ALT+L` always does.
Settings > System can lock and turn the screen off after some idle minutes (off by default).
Keep awake, and apps playing video, hold both off.

**It always locks before the computer sleeps**: closing the lid, the sleep key, `SUPER+SHIFT+L`,
the power menu or `systemctl suspend`. So the screen is locked when you open the lid, however long
it slept. The shell does this itself (`services/Logind.qml`), so it works with or without hypridle
and under `./try.sh`. It keeps a short "wait" on sleep (see `systemd-inhibit --list`: *Lock
screen*). When the computer is about to sleep it locks, waits until the lock screen is on screen,
then lets the sleep go on. logind never waits more than a few seconds, so this can't keep a
computer awake. `loginctl lock-session` locks too.

If the shell restarts while locked, the new one keeps the lock screen up. If it crashes and
starts again, it locks again at once (logind remembers the session was locked). Either way you
don't get Hyprland's "lock screen died" screen, and the computer isn't left open. If it ever
shows anyway, `SUPER+ALT+L` brings up hyprlock in its place.

## Screenshots and recording
| Keys | Does | Saved to |
|---|---|---|
| `Print` | the whole screen | `~/Pictures/Screenshots`, and copied |
| `SUPER+SHIFT+S` | an area (the screen freezes while you choose) | same |
| `SUPER+CTRL+S` | an area, then edit it in swappy | same |
| `SUPER+CTRL+R` | record the screen with sound; again to stop | `~/Videos/Recordings` |
| `SUPER+CTRL+SHIFT+R` | record an area; again to stop | same |
| `SUPER+SHIFT+C` | pick a colour; its code is copied | |

While recording, a stop button shows on the bar.

## Hidden workspaces
`SUPER+S` drops a scratchpad over the current workspace; `SUPER+ALT+S` puts the window there.
`SUPER+D` (Discord), `SUPER+M` (music: Spotify and others) and `CTRL+SHIFT+Esc` (btop) show or
hide their app on its own hidden workspace. The key finds the app's window wherever it is (another
setup may have put it on a hidden workspace of its own) and starts Discord or btop if they aren't
running. The apps it looks for are in `app_space(...)` at the end of `hypr/keybinds.lua`.

## Window gaps
Windows keep 5 px from the bar (`bar_gap` in `hypr/settings.lua`) and 10 px from the other edges
(`gaps_out`), 20 px when a workspace has one window (`gaps_single`). Hiding the bar
(`SUPER+SHIFT+B`) frees its space too, so windows grow into it. Game mode takes all gaps away.
The shell sets these (`hypr/gaps.lua`) when it starts, after every Hyprland reload, and when the
bar moves or hides.

## Terminal commands
The shell answers commands, for scripts or your own keys:
`qs -p ~/dotfiles/shell ipc call <target> <command> [value]`. `qs -p ~/dotfiles/shell ipc show` lists them.

| Target | Commands |
|---|---|
| `panel` | `toggle <name>`, `open <name> <page>`, `close`. Names: launcher, dashboard, control, session, sidebar, keys, settings, wallpapers. Pages: launcher `;` `:` `#`..., control `wifi` `bluetooth` `sound`, sidebar `inbox` `notes` `focus` `system`, settings `look` `bar` `widgets` `desktop` `panels` `system` `keys` |
| `volume` | `up`, `down`, `set <percent>`, `mute`, `mic` |
| `brightness` | `up`, `down`, `set <percent>` |
| `toggle` | `nightLight`, `keepAwake`, `gameMode`, `quiet` |
| `bluetooth` | `toggle`, `isOn` |
| `power` | `auto`, `set saver|balanced|performance`, `get` |
| `nightLight` | `toggle`, `warmth <kelvin>` (also turns it on) |
| `wallpaper` | `pick` (the picker), `next`, `previous`, `random`, `set <path>`, `get` |
| `theme` | `set <name>` |
| `bar` | `position top|bottom|left|right`, `hide` (hides or shows it) |
| `lock` | `lock`, `isLocked` |
| `recording` | `started`, `stopped` (record.sh tells the shell) |

Hyprland keys can also call the shell directly, which is faster:
`hl.dsp.global("myshell:<name>")`, written `shell("<name>")` in `hypr/shellbinds.lua`.
The names are in `shell/services/Shortcuts.qml`: launcher, notifications, clipboard, emoji, windows, dashboard,
commands, control, sidebar, keys, settings, session, bar, quiet, wallpapers, wallpaperNext, wallpaperRandom, focusTimer,
clearNotifications, volumeUp, volumeDown, brightnessUp, brightnessDown, mediaToggle, mediaNext,
mediaPrevious, mediaStop.
