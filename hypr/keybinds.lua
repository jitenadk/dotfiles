-- bind("KEYS", action, "what it does", flags). Keys are joined with +, and a list binds
-- several at once. The text shows in the shell's key cheat sheet (SUPER + /).
local s = require("settings")
local w = hl.dsp.window

local function bind(keys, action, description, flags)
    if type(description) == "table" then description, flags = nil, description end
    if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
    local f = { description = description }
    for k, v in pairs(flags or {}) do f[k] = v end
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do hl.bind(key, action, f) end
end

local locked = { locked = true }                       -- also works on the lock screen
local held   = { repeating = true }                    -- repeats while held
local both   = { locked = true, repeating = true }

-- Keys for the shell, screenshots, recording, media, brightness and locking
dofile(debug.getinfo(1, "S").source:match("^@(.*/)") .. "shellbinds.lua")


-------------------- Apps --------------------
bind("SUPER + Return", s.terminal, "Terminal")
bind("SUPER + W", s.browser, "Browser")
bind("SUPER + C", s.editor, "Editor")
bind("SUPER + E", s.files, "Files")
bind("CTRL + ALT + V", s.audio, "Sound mixer")

-------------------- Windows --------------------
bind("SUPER + Q", w.close(), "Close the window")
bind("SUPER + F", w.fullscreen({ mode = "fullscreen" }), "Fullscreen")
bind("SUPER + ALT + F", w.fullscreen({ mode = "maximized" }), "Maximise")
bind("SUPER + ALT + Space", w.float(), "Float or tile the window")
bind("SUPER + P", w.pin(), "Pin on every workspace")
bind("CTRL + SUPER + Backslash", w.center(), "Center a floating window")
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }), "Focus the window " .. dir)
    bind("SUPER + SHIFT + " .. dir, w.move({ direction = dir }), "Move the window " .. dir)
end
bind({ "SUPER + Z", "SUPER + mouse:272" }, w.drag(), "Drag the window", { mouse = true })
bind({ "SUPER + X", "SUPER + mouse:273" }, w.resize(), "Resize with the mouse", { mouse = true })

-- Grow or shrink by a percentage of the window's size
local function resize(x, y)
    return function()
        local win = hl.get_active_window()
        if win then hl.dispatch(w.resize({ x = win.size.x * x / 100, y = win.size.y * y / 100, relative = true })) end
    end
end
bind({ "SUPER + Minus", "SUPER + ALT + Left" }, resize(-10, 0), "Narrower", held)
bind({ "SUPER + Equal", "SUPER + ALT + Right" }, resize(10, 0), "Wider", held)
bind({ "SUPER + SHIFT + Minus", "SUPER + ALT + Up" }, resize(0, -10), "Shorter", held)
bind({ "SUPER + SHIFT + Equal", "SUPER + ALT + Down" }, resize(0, 10), "Taller", held)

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
bind("CTRL + SUPER + ALT + Backslash", float_at(0.55, 0.7), "Float big in the middle")
bind("SUPER + ALT + Backslash", float_at(0.25, 0.25, true), "Picture in picture")

-- Tabbed groups
bind("ALT + TAB", w.cycle_next(), "Next window", held)
bind("SHIFT + ALT + TAB", w.cycle_next({ next = false }), "Previous window", held)
bind("SUPER + Comma", hl.dsp.group.toggle(), "Make or break a tab group")
bind("SUPER + SHIFT + Comma", hl.dsp.group.lock(), "Lock the tab group")
bind("SUPER + U", w.move({ out_of_group = true }), "Take the window out of its group")
bind("CTRL + ALT + TAB", hl.dsp.group.next(), "Next tab", held)
bind("CTRL + SHIFT + ALT + TAB", hl.dsp.group.prev(), "Previous tab", held)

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
    bind("SUPER" .. key, go(here), "Go to workspace " .. n)
    bind("SUPER + ALT" .. key, send(here, true), "Move the window to workspace " .. n)
    bind("SUPER + SHIFT" .. key, send(here, false), "Send the window to workspace " .. n .. ", stay here")
    bind("CTRL + SUPER" .. key, go(group), "Go to workspace group " .. n)
    bind("CTRL + SUPER + ALT" .. key, send(group, true), "Move the window to group " .. n)
end
bind({ "CTRL + SUPER + Right", "SUPER + Page_Down" }, hl.dsp.focus({ workspace = "+1" }), "Next workspace", held)
bind({ "CTRL + SUPER + Left", "SUPER + Page_Up" }, hl.dsp.focus({ workspace = "-1" }), "Previous workspace", held)
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }), "Next workspace")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "-1" }), "Previous workspace")
bind("CTRL + SUPER + mouse_down", hl.dsp.focus({ workspace = "+10" }), "Next workspace group")
bind("CTRL + SUPER + mouse_up", hl.dsp.focus({ workspace = "-10" }), "Previous workspace group")
bind({ "CTRL + SUPER + SHIFT + Right", "SUPER + ALT + Page_Down" }, w.move({ workspace = "+1" }), "Move the window to the next workspace", held)
bind({ "CTRL + SUPER + SHIFT + Left", "SUPER + ALT + Page_Up" }, w.move({ workspace = "-1" }), "Move the window to the previous workspace", held)
bind("SUPER + ALT + mouse_down", w.move({ workspace = "+1" }), "Move the window to the next workspace")
bind("SUPER + ALT + mouse_up", w.move({ workspace = "-1" }), "Move the window to the previous workspace")

-- Scratchpad: a hidden workspace that drops over the current one
bind("SUPER + S", function()
    local open = hl.get_active_special_workspace()
    hl.dispatch(hl.dsp.workspace.toggle_special(open and (open.name:gsub("^special:", "")) or "special"))
end, "Show or hide the scratchpad")
bind({ "SUPER + ALT + S", "CTRL + SUPER + SHIFT + Up" }, w.move({ workspace = "special:special" }), "Move the window to the scratchpad")
bind("CTRL + SUPER + SHIFT + Down", w.move({ workspace = "e+0" }), "Bring the window back from the scratchpad")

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
bind("CTRL + SHIFT + Escape", app_space("sysmon", "btop", "foot -a btop btop"), "System monitor")
bind("SUPER + D", app_space("chat", "discord", "discord"), "Chat")
bind("SUPER + R", app_space("todo", "todoist", "todoist"), "To-do list")
bind("SUPER + M", app_space("music"), "Music")

-------------------- Sound, media, brightness --------------------
local volume = "wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ " .. s.volume_step
bind("XF86AudioRaiseVolume", volume .. "%+", "Louder", both)
bind("XF86AudioLowerVolume", volume .. "%-", "Quieter", both)
bind({ "XF86AudioMute", "SUPER + SHIFT + M" }, "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", "Mute", locked)
bind("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", "Mute the microphone", locked)

-------------------- Lock and sleep --------------------
bind("SUPER + SHIFT + L", "systemctl suspend", "Sleep", locked)  -- hypridle locks first

-- Types the newest clipboard entry, for places that block pasting
bind("CTRL + SHIFT + ALT + V", [[sleep 0.5; ydotool type -d 1 "$(cliphist list | head -1 | cliphist decode)"]], "Type the clipboard")
