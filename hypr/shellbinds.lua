-- Keys that use our shell. Loaded by keybinds.lua, and by ../try.sh into
-- another setup's Hyprland while you try the shell there.
-- Each key first drops whatever it did before, so it never does two things.
local here = debug.getinfo(1, "S").source:match("^@(.*/)")
local s = dofile(here .. "settings.lua")

local function bind(keys, action, flags)
    if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
        pcall(hl.unbind, key)
        hl.bind(key, action, flags)
    end
end
-- Something in our shell; the names are in shell/services/Shortcuts.qml
local function shell(name) return hl.dsp.global("myshell:" .. name) end

local locked = { locked = true }
local both   = { locked = true, repeating = true }

bind("SUPER + Space", shell("launcher"))
bind("SUPER + V", shell("clipboard"))
bind("SUPER + Period", shell("emoji"))
bind("SUPER + N", shell("control"))
bind("SUPER + A", shell("dashboard"))
bind("SUPER + K", shell("settings"))
bind("CTRL + ALT + Delete", shell("session"))
bind("CTRL + ALT + C", shell("clearNotifications"), locked)
bind("CTRL + SUPER + SHIFT + R", "qs -p " .. s.shell .. " kill")
bind("CTRL + SUPER + ALT + R", "qs -p " .. s.shell .. " kill; qs -p " .. s.shell .. " -d")

-- Screenshots and recording
bind("Print", s.scripts .. "/screenshot.sh screen", locked)
bind("SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area")
bind("SUPER + SHIFT + ALT + S", s.scripts .. "/screenshot.sh edit")
bind("CTRL + SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area-live")  -- without freezing the screen
bind("CTRL + ALT + R", s.scripts .. "/record.sh screen")
bind("SUPER + ALT + R", s.scripts .. "/record.sh sound")
bind("SUPER + SHIFT + ALT + R", s.scripts .. "/record.sh area")

-- Media and brightness
bind({ "XF86AudioPlay", "XF86AudioPause", "CTRL + SUPER + Space" }, shell("mediaToggle"), locked)
bind({ "XF86AudioNext", "CTRL + SUPER + Equal" }, shell("mediaNext"), locked)
bind({ "XF86AudioPrev", "CTRL + SUPER + Minus" }, shell("mediaPrevious"), locked)
bind({ "XF86AudioStop", "CTRL + SUPER + Backspace" }, shell("mediaStop"), locked)
bind("XF86MonBrightnessUp", shell("brightnessUp"), both)
bind("XF86MonBrightnessDown", shell("brightnessDown"), both)

-- Our lock screen, or hyprlock if the shell isn't running.
-- SUPER+ALT+L brings up hyprlock if the lock screen ever crashes.
bind("SUPER + L", "qs -p " .. s.shell .. " ipc call lock lock || pidof hyprlock || hyprlock", locked)
bind("SUPER + ALT + L", "pidof hyprlock || hyprlock", locked)
