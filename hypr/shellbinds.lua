-- Keys that use our shell. Loaded by keybinds.lua, by ../try.sh, and by the shell
-- itself after every Hyprland reload (so they also work inside another setup).
-- How bind() and section() work: see bindtools.lua. A * in front of the text also
-- puts the key under "Most used" in the key list (SUPER + /).
local here = debug.getinfo(1, "S").source:match("^@(.*/)")
local s = dofile(here .. "settings.lua")
local K = dofile(here .. "bindtools.lua")
local bind, section, locked, both = K.bind, K.section, K.locked, K.both

-- Something in our shell; the names are in shell/services/Shortcuts.qml
local function shell(name) return hl.dsp.global("myshell:" .. name) end

section("Panels")
bind("SUPER + Space", shell("launcher"), "*Launcher: apps, commands, calculator")
bind("SUPER + SHIFT + Space", shell("commands"), "*Command palette: every command, in groups")
bind("SUPER + V", shell("clipboard"), "*Clipboard history")
bind("SUPER + Period", shell("emoji"), "Emoji")
bind("SUPER + Tab", shell("windows"), "*Find an open window")
bind("SUPER + SHIFT + A", shell("dashboard"), "Dashboard: calendar, weather, music")
bind("SUPER + N", shell("notifications"), "*Notifications")
bind("SUPER + A", shell("control"), "*Control center: Wi-Fi, sound, toggles")
bind("SUPER + B", shell("sidebar"), "*Side panel: notifications, notes, timer")
bind("SUPER + Slash", shell("keys"), "*Every key, with search")
bind("SUPER + K", shell("settings"), "*Settings")
bind({ "SUPER + Escape", "CTRL + ALT + Delete" }, shell("session"), "*Power menu")
bind("SUPER + SHIFT + W", shell("wallpapers"), "*Wallpapers: pick one")

section("Shell")
bind("SUPER + SHIFT + B", shell("bar"), "Hide or show the bar")
bind("SUPER + SHIFT + N", shell("quiet"), "Do not disturb")
bind("CTRL + ALT + C", shell("clearNotifications"), "Clear notifications", locked)
bind("SUPER + ALT + W", shell("wallpaperNext"), "Next wallpaper")
bind("CTRL + SUPER + SHIFT + W", shell("wallpaperRandom"), "Random wallpaper")
bind("SUPER + SHIFT + T", shell("focusTimer"), "Start or pause the focus timer")
bind("CTRL + SUPER + SHIFT + R", "qs -p " .. s.shell .. " kill", "Quit the shell")
bind("CTRL + SUPER + ALT + R", "qs -p " .. s.shell .. " kill; qs -p " .. s.shell .. " -d", "Restart the shell")

section("Sound and screen")
-- How much one press changes is in Settings > System (or settings.json, "controls")
bind({ "XF86AudioRaiseVolume", "SUPER + bracketright" }, shell("volumeUp"), "*Louder", both)
bind({ "XF86AudioLowerVolume", "SUPER + bracketleft" }, shell("volumeDown"), "*Quieter", both)
bind({ "XF86AudioMute", "SUPER + SHIFT + M" }, "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "*Mute", locked)
bind({ "XF86AudioMicMute", "SUPER + ALT + M" }, "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "Mute the microphone", locked)
bind({ "XF86MonBrightnessUp", "SUPER + SHIFT + bracketright" }, shell("brightnessUp"), "*Brighter", both)
bind({ "XF86MonBrightnessDown", "SUPER + SHIFT + bracketleft" }, shell("brightnessDown"), "*Dimmer", both)

section("Music")
bind({ "XF86AudioPlay", "XF86AudioPause", "CTRL + SUPER + Space" }, shell("mediaToggle"), "Play or pause", locked)
bind({ "XF86AudioNext", "CTRL + SUPER + Equal" }, shell("mediaNext"), "Next track", locked)
bind({ "XF86AudioPrev", "CTRL + SUPER + Minus" }, shell("mediaPrevious"), "Previous track", locked)
bind({ "XF86AudioStop", "CTRL + SUPER + Backspace" }, shell("mediaStop"), "Stop playing", locked)

section("Screenshots and recording")
bind("Print", s.scripts .. "/screenshot.sh screen", "*Screenshot of the screen", locked)
bind("SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area", "*Screenshot of an area")
bind("SUPER + SHIFT + ALT + S", s.scripts .. "/screenshot.sh edit", "Screenshot an area and edit it")
bind("CTRL + SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area-live", "Screenshot an area without freezing")
bind("CTRL + ALT + R", s.scripts .. "/record.sh screen", "Record the screen (again to stop)")
bind("SUPER + ALT + R", s.scripts .. "/record.sh sound", "Record the screen with sound")
bind("SUPER + SHIFT + ALT + R", s.scripts .. "/record.sh area", "Record an area")
bind("SUPER + SHIFT + C", "hyprpicker -a", "Pick a colour from the screen")

section("Lock and power")
-- Our lock screen, or hyprlock if the shell isn't running.
-- SUPER+ALT+L brings up hyprlock if the lock screen ever crashes.
bind("SUPER + L", "qs -p " .. s.shell .. " ipc call lock lock || pidof hyprlock || hyprlock", "*Lock", locked)
bind("SUPER + ALT + L", "pidof hyprlock || hyprlock", "Lock with hyprlock (spare)", locked)
bind("SUPER + SHIFT + L", "systemctl suspend", "Sleep", locked)  -- hypridle locks first
