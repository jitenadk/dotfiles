-- Every key that isn't about the shell. The shell's own keys (panels, screenshots, sound,
-- brightness, lock) are in shellbinds.lua, loaded first.
--   bind("KEYS", action, "what it does", flags)
-- Keys are joined with +; a list binds several at once. The text is what the key list
-- (SUPER + /) shows, under the last section(); a * in front also puts it under "Most used".
-- More about bind() in bindtools.lua.
local here = debug.getinfo(1, "S").source:match("^@(.*/)")
local s = dofile(here .. "settings.lua")
local K = dofile(here .. "bindtools.lua")
local bind, section, locked, held, both = K.bind, K.section, K.locked, K.held, K.both
local w = hl.dsp.window

dofile(here .. "shellbinds.lua")


section("Apps")
bind("SUPER + Return", s.terminal, "*Terminal")
bind("SUPER + W", s.browser, "*Browser")
bind("SUPER + C", s.editor, "Editor")
bind("SUPER + E", s.files, "*Files")
bind("SUPER + CTRL + V", s.audio, "Sound mixer")
-- Types the newest clipboard entry, for places that block pasting
bind("SUPER + SHIFT + V", [[sleep 0.5; ydotool type -d 1 "$(cliphist list | head -1 | cliphist decode)"]], "Type the clipboard")

section("Windows")
bind("SUPER + Q", w.close(), "*Close the window")
bind("SUPER + F", w.fullscreen({ mode = "fullscreen" }), "*Fullscreen")
bind("SUPER + ALT + F", w.fullscreen({ mode = "maximized" }), "Maximise")
bind("SUPER + ALT + Space", w.float(), "*Float or tile the window")
bind("SUPER + ALT + C", w.center(), "Center a floating window")
bind("SUPER + P", w.pin(), "Pin on every workspace")
for _, dir in ipairs({ "left", "right", "up", "down" }) do
    bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }), "Focus the window " .. dir)
    bind("SUPER + SHIFT + " .. dir, w.move({ direction = dir }), "Move the window " .. dir)
end
bind("SUPER + mouse:272", w.drag(), "Drag the window", { mouse = true })
bind("SUPER + mouse:273", w.resize(), "Resize with the mouse", { mouse = true })

-- Grow or shrink by a tenth of the window's size
local function resize(x, y)
    return function()
        local win = hl.get_active_window()
        if win then hl.dispatch(w.resize({ x = win.size.x * x / 100, y = win.size.y * y / 100, relative = true })) end
    end
end
bind("SUPER + ALT + Left", resize(-10, 0), "Narrower", held)
bind("SUPER + ALT + Right", resize(10, 0), "Wider", held)
bind("SUPER + ALT + Up", resize(0, -10), "Shorter", held)
bind("SUPER + ALT + Down", resize(0, 10), "Taller", held)

-- A small floating window in the bottom right corner, on every workspace
bind("SUPER + ALT + Backslash", function()
    local win, mon = hl.get_active_window(), hl.get_active_monitor()
    if not (win and mon) then return end
    local x, y = math.floor(mon.width * 0.25), math.floor(mon.height * 0.25)
    hl.dispatch(w.float({ action = "on" }))
    hl.dispatch(w.resize({ x = x, y = y, relative = false }))
    hl.dispatch(w.move({ x = mon.x + mon.width - x - 30, y = mon.y + mon.height - y - 30, relative = false }))
    hl.dispatch(w.pin({ action = "on" }))
end, "Picture in picture")

section("Tab groups")
bind("ALT + TAB", w.cycle_next(), "Next window", held)
bind("SHIFT + ALT + TAB", w.cycle_next({ next = false }), "Previous window", held)
bind("SUPER + Comma", hl.dsp.group.toggle(), "Make or break a tab group (click a tab to switch)")

section("Workspaces")
for n = 1, 10 do
    local key = " + " .. n % 10
    bind("SUPER" .. key, hl.dsp.focus({ workspace = n }), (n == 1 and "*" or "") .. "Go to workspace " .. n)
    bind("SUPER + SHIFT" .. key, w.move({ workspace = n, follow = true }), (n == 1 and "*" or "") .. "Move the window to workspace " .. n)
end
bind("SUPER + CTRL + Right", hl.dsp.focus({ workspace = "+1" }), "Next workspace", held)
bind("SUPER + CTRL + Left", hl.dsp.focus({ workspace = "-1" }), "Previous workspace", held)
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }), "Next workspace")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "-1" }), "Previous workspace")
bind("SUPER + CTRL + SHIFT + Right", w.move({ workspace = "+1" }), "Move the window to the next workspace", held)
bind("SUPER + CTRL + SHIFT + Left", w.move({ workspace = "-1" }), "Move the window to the previous workspace", held)

section("Hidden workspaces")
-- Scratchpad: a hidden workspace that drops over the current one
bind("SUPER + S", function()
    local open = hl.get_active_special_workspace()
    hl.dispatch(hl.dsp.workspace.toggle_special(open and (open.name:gsub("^special:", "")) or "special"))
end, "Show or hide the scratchpad")
bind("SUPER + ALT + S", w.move({ workspace = "special:special" }), "Move the window to the scratchpad")

-- An app on its own hidden workspace. The key shows or hides the workspace the app's window is
-- on (another setup's rules may have put it on a different one), and starts the app if it
-- isn't running.
local function app_space(name, classes, command)
    return function()
        for _, win in ipairs(hl.get_windows() or {}) do
            local class = (win.class or ""):lower()
            for _, c in ipairs(classes) do
                if class == c then
                    local ws = win.workspace and win.workspace.name or ""
                    if ws:match("^special:") then
                        return hl.dispatch(hl.dsp.workspace.toggle_special((ws:gsub("^special:", ""))))
                    end
                    -- On a normal workspace: put it on its hidden one, then show that
                    hl.dispatch(w.move({ workspace = "special:" .. name, window = "address:" .. win.address, follow = false }))
                    return hl.dispatch(hl.dsp.workspace.toggle_special(name))
                end
            end
        end
        hl.dispatch(hl.dsp.workspace.toggle_special(name))
        if command then hl.dispatch(hl.dsp.exec_cmd(command, { workspace = "special:" .. name })) end
    end
end
bind("CTRL + SHIFT + Escape", app_space("sysmon", { "btop" }, "foot -a btop btop"), "System monitor")
bind("SUPER + D", app_space("chat", { "discord", "vesktop", "webcord" }, "discord"), "*Chat (Discord)")
bind("SUPER + M", app_space("music", { "spotify", "feishin", "youtube-music", "tidal-hifi" }), "*Music")
