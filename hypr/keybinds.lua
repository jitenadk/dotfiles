-- bind("KEYS", action, flags). Keys are joined with +, and a list binds several at once.
local s = require("settings")
local w = hl.dsp.window

local function bind(keys, action, flags)
    if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do hl.bind(key, action, flags) end
end
-- Something in our shell; the names are in shell/services/Shortcuts.qml
local function shell(name) return hl.dsp.global("myshell:" .. name) end

local locked = { locked = true }                       -- also works on the lock screen
local held   = { repeating = true }                    -- repeats while held
local both   = { locked = true, repeating = true }

-------------------- Shell --------------------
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

-------------------- Apps --------------------
bind("SUPER + Return", s.terminal)
bind("SUPER + W", s.browser)
bind("SUPER + C", s.editor)
bind("SUPER + E", s.files)
bind("CTRL + ALT + V", s.audio)

-------------------- Windows --------------------
bind("SUPER + Q", w.close())
bind("SUPER + F", w.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", w.fullscreen({ mode = "maximized" }))
bind("SUPER + ALT + Space", w.float())
bind("SUPER + P", w.pin())
bind("CTRL + SUPER + Backslash", w.center())
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
    bind("SUPER + SHIFT + " .. dir, w.move({ direction = dir }))
end
bind({ "SUPER + Z", "SUPER + mouse:272" }, w.drag(), { mouse = true })
bind({ "SUPER + X", "SUPER + mouse:273" }, w.resize(), { mouse = true })

-- Grow or shrink by a percentage of the window's size
local function resize(x, y)
    return function()
        local win = hl.get_active_window()
        if win then hl.dispatch(w.resize({ x = win.size.x * x / 100, y = win.size.y * y / 100, relative = true })) end
    end
end
bind({ "SUPER + Minus", "SUPER + ALT + Left" }, resize(-10, 0), held)
bind({ "SUPER + Equal", "SUPER + ALT + Right" }, resize(10, 0), held)
bind({ "SUPER + SHIFT + Minus", "SUPER + ALT + Up" }, resize(0, -10), held)
bind({ "SUPER + SHIFT + Equal", "SUPER + ALT + Down" }, resize(0, 10), held)

-- Float the window at a share of the screen. corner = bottom right and pinned
local function float_at(share_x, share_y, corner)
    return function()
        local win, mon = hl.get_active_window(), hl.get_active_monitor()
        if not (win and mon) then return end
        local x, y = math.floor(mon.width * share_x), math.floor(mon.height * share_y)
        hl.dispatch(w.float({ action = "on" }))
        hl.dispatch(w.resize({ x = x, y = y, relative = false }))
        if not corner then return hl.dispatch(w.center()) end
        hl.dispatch(w.move({ x = mon.x + mon.width - x - 30, y = mon.y + mon.height - y - 30, relative = false }))
        hl.dispatch(w.pin({ action = "on" }))
    end
end
bind("CTRL + SUPER + ALT + Backslash", float_at(0.55, 0.7))
bind("SUPER + ALT + Backslash", float_at(0.25, 0.25, true))

-- Tabbed groups
bind("ALT + TAB", w.cycle_next(), held)
bind("SHIFT + ALT + TAB", w.cycle_next({ next = false }), held)
bind("SUPER + Comma", hl.dsp.group.toggle())
bind("SUPER + SHIFT + Comma", hl.dsp.group.lock())
bind("SUPER + U", w.move({ out_of_group = true }))
bind("CTRL + ALT + TAB", hl.dsp.group.next(), held)
bind("CTRL + SHIFT + ALT + TAB", hl.dsp.group.prev(), held)

-------------------- Workspaces --------------------
-- 1-10 are group one, 11-20 group two, and so on. SUPER+3 stays inside the current group.
local function current() return math.max(1, (hl.get_active_workspace() or { id = 1 }).id) end
local function in_group(n) return (current() - 1) // 10 * 10 + n end
local function to_group(n) return (n - 1) * 10 + (current() - 1) % 10 + 1 end
local function go(target) return function() hl.dispatch(hl.dsp.focus({ workspace = target() })) end end
local function send(target, follow)
    return function() hl.dispatch(w.move({ workspace = target(), follow = follow })) end
end
for n = 1, 10 do
    local key = " + " .. n % 10
    local here, group = function() return in_group(n) end, function() return to_group(n) end
    bind("SUPER" .. key, go(here))
    bind("SUPER + ALT" .. key, send(here, true))
    bind("SUPER + SHIFT" .. key, send(here, false))
    bind("CTRL + SUPER" .. key, go(group))
    bind("CTRL + SUPER + ALT" .. key, send(group, true))
end
bind({ "CTRL + SUPER + Right", "SUPER + Page_Down" }, hl.dsp.focus({ workspace = "+1" }), held)
bind({ "CTRL + SUPER + Left", "SUPER + Page_Up" }, hl.dsp.focus({ workspace = "-1" }), held)
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }))
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "-1" }))
bind("CTRL + SUPER + mouse_down", hl.dsp.focus({ workspace = "+10" }))
bind("CTRL + SUPER + mouse_up", hl.dsp.focus({ workspace = "-10" }))
bind({ "CTRL + SUPER + SHIFT + Right", "SUPER + ALT + Page_Down" }, w.move({ workspace = "+1" }), held)
bind({ "CTRL + SUPER + SHIFT + Left", "SUPER + ALT + Page_Up" }, w.move({ workspace = "-1" }), held)
bind("SUPER + ALT + mouse_down", w.move({ workspace = "+1" }))
bind("SUPER + ALT + mouse_up", w.move({ workspace = "-1" }))

-- Scratchpad: a hidden workspace that drops over the current one
bind("SUPER + S", function()
    local open = hl.get_active_special_workspace()
    hl.dispatch(hl.dsp.workspace.toggle_special(open and (open.name:gsub("^special:", "")) or "special"))
end)
bind({ "SUPER + ALT + S", "CTRL + SUPER + SHIFT + Up" }, w.move({ workspace = "special:special" }))
bind("CTRL + SUPER + SHIFT + Down", w.move({ workspace = "e+0" }))

-- Hidden workspaces that start their app if it isn't running
local function app_space(name, class, command)
    return function()
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
        for _, win in ipairs(hl.get_windows() or {}) do
            if win.class:lower() == class then return end
        end
        if command then hl.dispatch(hl.dsp.exec_cmd(command)) end
    end
end
bind("CTRL + SHIFT + Escape", app_space("sysmon", "btop", "foot -a btop btop"))
bind("SUPER + D", app_space("chat", "discord", "discord"))
bind("SUPER + R", app_space("todo", "todoist", "todoist"))
bind("SUPER + M", app_space("music"))

-------------------- Screenshots and recording --------------------
bind("Print", s.scripts .. "/screenshot.sh screen", locked)
bind("SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area")
bind("SUPER + SHIFT + ALT + S", s.scripts .. "/screenshot.sh edit")
bind("CTRL + SUPER + SHIFT + S", s.scripts .. "/screenshot.sh area-live")  -- without freezing the screen
bind("CTRL + ALT + R", s.scripts .. "/record.sh screen")
bind("SUPER + ALT + R", s.scripts .. "/record.sh sound")
bind("SUPER + SHIFT + ALT + R", s.scripts .. "/record.sh area")
bind("SUPER + SHIFT + C", "hyprpicker -a")

-------------------- Sound, media, brightness --------------------
local volume = "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ " .. s.volume_step
bind("XF86AudioRaiseVolume", volume .. "%+", both)
bind("XF86AudioLowerVolume", volume .. "%-", both)
bind({ "XF86AudioMute", "SUPER + SHIFT + M" }, "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", locked)
bind("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", locked)
bind({ "XF86AudioPlay", "XF86AudioPause", "CTRL + SUPER + Space" }, shell("mediaToggle"), locked)
bind({ "XF86AudioNext", "CTRL + SUPER + Equal" }, shell("mediaNext"), locked)
bind({ "XF86AudioPrev", "CTRL + SUPER + Minus" }, shell("mediaPrevious"), locked)
bind({ "XF86AudioStop", "CTRL + SUPER + Backspace" }, shell("mediaStop"), locked)
bind("XF86MonBrightnessUp", shell("brightnessUp"), both)
bind("XF86MonBrightnessDown", shell("brightnessDown"), both)

-------------------- Lock and sleep --------------------
-- Our lock screen, or hyprlock if the shell isn't running.
-- SUPER+ALT+L brings up hyprlock if the lock screen ever crashes.
bind("SUPER + L", "qs -p " .. s.shell .. " ipc call lock lock || pidof hyprlock || hyprlock", locked)
bind("SUPER + ALT + L", "pidof hyprlock || hyprlock", locked)
bind("SUPER + SHIFT + L", "systemctl suspend", locked)  -- hypridle locks first

-- Types the newest clipboard entry, for places that block pasting
bind("CTRL + SHIFT + ALT + V", [[sleep 0.5; ydotool type -d 1 "$(cliphist list | head -1 | cliphist decode)"]])
