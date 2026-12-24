-- How keybinds.lua and shellbinds.lua bind keys. You don't need to change this file.
--
--   section("Windows")                                 -- the heading in SUPER + / for the keys below it
--   bind("SUPER + Q", action, "Close the window")      -- one key
--   bind({ "SUPER + Z", "SUPER + mouse:272" }, ...)    -- several keys doing the same thing
--   bind("SUPER + Q", action, "*Close the window")     -- a * in front also lists it under "Most used"
--   bind(key, action, "text", { locked = true })       -- flags: locked (works on the lock screen),
--                                                      -- repeating (repeats while held), mouse
-- action is a program to run (a string), a Hyprland action (hl.dsp...), or a Lua function.
-- Each key first drops whatever it did before, so loading the files again never doubles a key.
local M = {}

-- Hyprland drops a key only when its modifiers are written in the same order as when it was
-- bound ("CTRL + SUPER + Right" is not "SUPER + CTRL + Right"), so try every order. Without
-- this, another setup's key (Caelestia's, under ./try.sh) stays and both run.
local function unbind_all(key)
    local parts = {}
    for p in key:gmatch("[^+]+") do parts[#parts + 1] = p:match("^%s*(.-)%s*$") end
    local last = table.remove(parts)
    local function each(done, left)
        if #left == 0 then
            local t = {}
            for _, p in ipairs(done) do t[#t + 1] = p end
            t[#t + 1] = last
            pcall(hl.unbind, table.concat(t, " + "))
            return
        end
        for i = 1, #left do
            local rest = {}
            for j = 1, #left do if j ~= i then rest[#rest + 1] = left[j] end end
            done[#done + 1] = left[i]; each(done, rest); done[#done] = nil
        end
    end
    each({}, parts)
end
local group = "Other"

function M.section(name) group = name end

function M.bind(keys, action, description, flags)
    if type(description) == "table" then description, flags = nil, description end
    if type(action) == "string" then action = hl.dsp.exec_cmd(action) end
    local f = {}
    for k, v in pairs(flags or {}) do f[k] = v end
    if description then
        local star = description:sub(1, 1) == "*"
        if star then description = description:sub(2) end
        -- SUPER + / reads this back as: heading · ★ text
        f.description = group .. " · " .. (star and "★ " or "") .. description
    end
    for _, key in ipairs(type(keys) == "table" and keys or { keys }) do
        unbind_all(key)
        hl.bind(key, action, f)
    end
end

M.locked = { locked = true }                    -- also works on the lock screen
M.held   = { repeating = true }                 -- repeats while held
M.both   = { locked = true, repeating = true }

return M
