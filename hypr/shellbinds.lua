-- Keys that use our shell. Loaded by keybinds.lua, by ../try.sh, and by the shell
-- itself after every Hyprland reload (so they also work inside another setup).
-- Each key first drops whatever it did before, so it never does two things.
-- The text after each key is what the key cheat sheet (SUPER + /) shows.
local here = debug.getinfo(1, "S").source:match("^@(.*/)")
local s = dofile(here .. "settings.lua")

local function bind(keys, action, description, flags)
    if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
    local f = { description = description }
    for k, v in pairs(flags or {}) do f[k] = v end
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
        pcall(hl.unbind, key)
        hl.bind(key, action, f)
    end
end
-- Something in our shell; the names are in shell/services/Shortcuts.qml
local function shell(name) return hl.dsp.global("myshell:" .. name) end

local locked = { locked = true }
local both   = { locked = true, repeating = true }

-- Panels
bind("SUPER + Space", shell("launcher"), "Launcher")
bind("SUPER + V", shell("clipboard"), "Clipboard history")
bind("SUPER + Period", shell("emoji"), "Emoji")
bind("SUPER + Tab", shell("windows"), "Find an open window")
bind("SUPER + A", shell("dashboard"), "Dashboard")
bind("SUPER + N", shell("control"), "Control center")
bind("SUPER + B", shell("sidebar"), "Side panel: notifications, notes, timer")
bind("SUPER + Slash", shell("keys"), "These keys")
bind("SUPER + K", shell("settings"), "Settings")
bind({ "CTRL + ALT + Delete", "SUPER + Escape" }, shell("session"), "Power menu")

-- Shell
bind("SUPER + SHIFT + B", shell("bar"), "Hide or show the bar")
bind("SUPER + SHIFT + N", shell("quiet"), "Do not disturb")
bind("CTRL + ALT + C", shell("clearNotifications"), "Clear notifications", locked)
bind("SUPER + SHIFT + W", shell("wallpaperNext"), "Next wallpaper")
bind("CTRL + SUPER + SHIFT + W", shell("wallpaperRandom"), "Random wallpaper")
bind("SUPER + SHIFT + T", shell("focusTimer"), "Start or pause the focus timer")
bind("CTRL + SUPER + SHIFT + R", "qs -p " .. s.shell .. " kill", "Quit the shell")
bind("CTRL + SUPER + ALT + R", "qs -p " .. s.shell .. " kill; qs -p " .. s.shell .. " -d", "Restart the shell")

-- Screenshots and recording
bind("Print", s.scripts .. "/screenshot.sh screen", "Screenshot of the screen", locked)
bind("SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area", "Screenshot of an area")
bind("SUPER + SHIFT + ALT + S", s.scripts .. "/screenshot.sh edit", "Screenshot an area and edit it")
bind("CTRL + SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area-live", "Screenshot an area without freezing")
bind("CTRL + ALT + R", s.scripts .. "/record.sh screen", "Record the screen (again to stop)")
bind("SUPER + ALT + R", s.scripts .. "/record.sh sound", "Record the screen with sound")
bind("SUPER + SHIFT + ALT + R", s.scripts .. "/record.sh area", "Record an area")
bind("SUPER + SHIFT + C", "hyprpicker -a", "Pick a colour from the screen")

-- Media and brightness
bind({ "XF86AudioPlay", "XF86AudioPause", "CTRL + SUPER + Space" }, shell("mediaToggle"), "Play or pause", locked)
bind({ "XF86AudioNext", "CTRL + SUPER + Equal" }, shell("mediaNext"), "Next track", locked)
bind({ "XF86AudioPrev", "CTRL + SUPER + Minus" }, shell("mediaPrevious"), "Previous track", locked)
bind({ "XF86AudioStop", "CTRL + SUPER + Backspace" }, shell("mediaStop"), "Stop playing", locked)
bind("XF86MonBrightnessUp", shell("brightnessUp"), "Brighter", both)
bind("XF86MonBrightnessDown", shell("brightnessDown"), "Dimmer", both)

-- Our lock screen, or hyprlock if the shell isn't running.
-- SUPER+ALT+L brings up hyprlock if the lock screen ever crashes.
bind("SUPER + L", "qs -p " .. s.shell .. " ipc call lock lock || pidof hyprlock || hyprlock", "Lock", locked)
bind("SUPER + ALT + L", "pidof hyprlock || hyprlock", "Lock with hyprlock (spare)", locked)
