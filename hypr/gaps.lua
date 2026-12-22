-- Gaps around windows. The shell runs this (shell/services/Gaps.qml) at start, after every
-- Hyprland reload, and when the bar moves or hides or game mode changes, with myshell_bar set.
-- The bar's edge gets a small gap (s.bar_gap: the bar has its own space above that), the other
-- edges s.gaps_out, or s.gaps_single when a workspace has one window. A hidden bar leaves no
-- space, so windows grow into it. Game mode: no gaps at all.
local here = debug.getinfo(1, "S").source:match("^@(.*/)")
local s = dofile(here .. "settings.lua")
local bar = myshell_bar or {}

local function gaps(n)
    if bar.gaming then return 0 end
    local g = { top = n, right = n, bottom = n, left = n }
    if bar.edge and not bar.hidden then g[bar.edge] = s.bar_gap end
    return g
end
hl.config({ general = { gaps_in = bar.gaming and 0 or s.gaps_in, gaps_out = gaps(s.gaps_out) } })
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = gaps(s.gaps_single) })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = gaps(s.gaps_single) })
