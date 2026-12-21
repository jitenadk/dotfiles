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
        pcall(hl.unbind, key)
        hl.bind(key, action, f)
    end
end

M.locked = { locked = true }                    -- also works on the lock screen
M.held   = { repeating = true }                 -- repeats while held
M.both   = { locked = true, repeating = true }

return M
