# How this shell works

## The idea
Every file has one job, and they connect like this:

```
settings.json <-> Config  --+
themes/*.json  -> Theme   --+--> components --> widgets (on the bar)
system         -> services -+               --> panels  (open from the edges)
```

- **Config** holds your choices, **Theme** your colours, **services** what the computer is doing.
- Widgets and panels only *display* those and call their functions.
- QML updates itself. If a label says `text: Audio.volume`, it changes whenever the volume does.

## The folders
| Folder | Job | Edit it when you want to... |
|---|---|---|
| `shell/shell.qml` | Starting point; creates the windows for each screen | add a whole new window |
| `shell/config/` | `Config.qml` (settings) and `Theme.qml` (colours) | add a setting or a colour |
| `shell/themes/` | One JSON file of 9 colours per theme | add a theme |
| `shell/data/` | Lists the shell reads, like the emoji | add searchable things |
| `shell/services/` | Talk to the system: audio, network, media, notifications | show new information |
| `shell/components/` | Reusable parts: Shaped, Glass, Island, Button, Label, Icon, Slider, Pill, Ring, Graph, Keycap | restyle everything at once |
| `shell/widgets/` | Things on the bar, one file each | change or add a bar item |
| `shell/cards/` | What the hover cards show, one file each | change what pointing at a widget shows |
| `shell/panels/` | Launcher, control center, side panel, settings, and so on | change or add a panel |

## The other dotfiles
| Folder | What |
|---|---|
| `foot/` | Terminal. Colours follow the shell theme in new windows |
| `fish/` | Shell commands: abbreviations like `gs` for `git status`, and `update` |
| `fastfetch/` | The system summary shown when a terminal opens |

## The Hyprland files
Hyprland manages windows and keys; the shell draws the bar and panels.

| File in `hypr/` | Job |
|---|---|
| `hyprland.lua` | Starting point; loads the others |
| `settings.lua` | **Start here:** apps, gaps, rounding, touchpad, colours |
| `keybinds.lua` | Every shortcut, except... |
| `shellbinds.lua` | ...the ones that use the shell (panels, screenshots, media, brightness, lock). The shell loads these itself after every Hyprland reload, so they also work inside Caelestia's session |
| `rules.lua` | Which windows float, are see-through, or open on a hidden workspace |
| `look.lua` / `input.lua` / `env.lua` | Animations and blur / keyboard and touchpad / environment |
| `autostart.lua` | What starts when you log in |
| `hyprlock.conf` / `hypridle.conf` | Lock screen / when to lock, turn the screen off and sleep |
| `scripts/` | Screenshots and recording |

Add a shortcut in `keybinds.lua` (the text is what the key list, `SUPER+/`, shows):
```lua
bind("SUPER + G", "steam", "Steam")                            -- run a program
```
and one that opens something in our shell in `shellbinds.lua`:
```lua
bind("SUPER + Y", shell("control"), "Control center")
```
The names `shell(...)` accepts are listed in `shell/services/Shortcuts.qml`.

Check your changes before logging out:
`Hyprland --verify-config --config ~/dotfiles/hypr/hyprland.lua`

## "I want to change..."
| What | File |
|---|---|
| The shape of everything (leaf, round, square) | `Theme.corner()` in `config/Theme.qml`; `components/Shaped.qml` uses it |
| How all buttons look | `components/Button.qml` |
| Hover cards: when they show and how they move | `services/Hover.qml` (timing), `panels/HoverCard.qml` (the card); what each shows is in `cards/` |
| The side panel and its tabs | `panels/SidePanel.qml`; notes are kept by `services/Notes.qml`, the timer is `services/Focus.qml` |
| The key list (`SUPER+/`) | `panels/KeysPanel.qml`; it reads `hyprctl binds` |
| Locking and screen off when idle | `services/Idle.qml`; the minutes are in Settings > System |
| Stepping through wallpapers | `services/Wallpapers.qml` |
| How islands stretch into panels, and the timing | `components/Island.qml`; the curves are in `config/Theme.qml` (`spring`, `exit`) |
| The see-through surface and its edge | `components/Glass.qml`; blur is a layer rule in `hypr/rules.lua` |
| Which island opens a panel, and its size | `panels/ShellWindow.qml` (`panels:` on each `Island`) |
| What shows when volume or brightness changes | `panels/OsdPeek.qml`; when, `services/Osd.qml` |
| The workspace dots and stretching blob | `widgets/Workspaces.qml` |
| What the launcher can do | `panels/AppLauncher.qml` (`results`) |
| The quick toggles | `panels/ControlCenter.qml` (`Toggle`, or `MenuToggle` for one with a list) |
| The dashboard (`SUPER+A`) | `panels/Dashboard.qml`; weather is `services/Weather.qml`, the calendar `components/Calendar.qml` |
| What quick toggles do | `services/Toggles.qml` (night light, keep awake, power profile, game mode, recording) |
| The sound menu | `panels/AudioMenu.qml` |
| Low battery warnings | `services/Battery.qml`; the levels are in `settings.json` |
| The lock screen | `panels/LockSurface.qml` (looks), `panels/Lock.qml` (password check, using the system's `/etc/pam.d/login`) |
| The home screen: wallpaper fade and big clock | `panels/Background.qml` |
| Terminal colours | `config/Theme.qml` writes them; `foot/foot.ini` reads them |
| The Wi-Fi or Bluetooth list | `panels/WifiMenu.qml`, `panels/BluetoothMenu.qml`; the data comes from `services/Net.qml` |
| How list entries look | `components/ListRow.qml` |
| The power menu | `panels/SessionMenu.qml`; its commands are in `settings.json` |
| The clock format | `widgets/Clock.qml` |
| What a keybind can call | `services/Shortcuts.qml` (or `services/Ipc.qml` for terminal commands) |

## QML in one minute
```qml
import qs.components              // use files from shell/components
import qs.config

Button {                          // an object
    property int count: 0         // your own variable
    icon: "add"                   // set a property
    text: "Clicked " + count      // updates whenever count changes
    tint: Theme.accent
    onClicked: count++            // runs when clicked
}
```
`id: name` lets other lines in the same file refer to an object. A file called
`Foo.qml` can be used as `Foo {}`. Files starting with `pragma Singleton`
(Config, Theme and most services) exist once and are used by name from anywhere.

## Walkthrough: a widget with its own setting
**1. Add the setting** in `config/Config.qml`, inside the `bar` block:
```qml
property string greeting: "Hi"
```
**2. Create** `widgets/Greeting.qml`:
```qml
import qs.components
import qs.config
import qs.services

Button {
    text: Config.bar.greeting
    tint: Theme.accent
    onClicked: Panels.toggle("control")
}
```
**3. Show it:** Settings > Widgets > pick a section > Greeting.

**4. Change it:** edit `"greeting"` in `settings.json` and save.

To put it in the Settings panel too, copy a similar `Choice`, `Range` or `Switch`
line in `panels/Settings.qml`. If you put the bar on the left or right, keep widgets narrow or use an icon.

## Add a panel
1. Create `panels/MyPanel.qml` with an `Item { }` as its root.
2. In `panels/ShellWindow.qml`, pick the island it should grow from. Add your name to its
   `want:` list, a line to its `panels:` like `mypanel: { w: 400, h: 300, item: mine }`,
   and `Component { id: mine; MyPanel {} }` next to the others.
3. Open it with `Panels.toggle("mypanel")`, or from a terminal:
   `qs -p ~/dotfiles/shell ipc call panel toggle mypanel`

## Add a theme
Copy `themes/nord.json` to a new name and change the colours. It appears in Settings.

## When something breaks
- Run `./try.sh` and read that terminal: errors name the file and line, like `@panels/ShellWindow.qml[12:5]`.
- Saving a QML file reloads the shell. If it doesn't, save again.
- If a saved file has an error, the message is in the terminal. Fix it and save again.
- `console.log("here", value)` prints to the same terminal.
- `git diff` shows what you changed. `git restore <file>` throws away that file's changes for good.

## Save your work to GitHub
```sh
cd ~/dotfiles
git status                  # what changed
git add -A
git commit -m "Add greeting widget"
git push
```
Commit after each small change that works, so there's always a good version to go back to.
For a big experiment, use a branch: `git switch -c lockscreen`.

Never put passwords or API keys in these files.

## Learn more
- Quickshell: https://quickshell.org/docs/
- QML: https://doc.qt.io/qt-6/qmlapplications.html
- Icon names: https://fonts.google.com/icons
