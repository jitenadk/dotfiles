local s = require("settings")

hl.config({
    input = {
        kb_layout      = s.keyboard,
        repeat_delay   = 250,
        repeat_rate    = 35,
        focus_on_close = 1,
        touchpad       = {
            natural_scroll       = s.natural_scroll,
            disable_while_typing = true,
            scroll_factor        = s.touchpad_speed,
        },
    },
    binds    = { scroll_event_delay = 0 },
    cursor   = { hotspot_padding = 1 },
    gestures = { workspace_swipe_distance = 700, workspace_swipe_cancel_ratio = 0.15 },
})

-- Touchpad: 4 fingers sideways changes workspace, 3 fingers up/down shows or hides the scratchpad
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "up", action = "special", workspace_name = "special" })
hl.gesture({ fingers = 3, direction = "down", action = function()
    local open = hl.get_active_special_workspace()
    if open then hl.dispatch(hl.dsp.workspace.toggle_special((open.name:gsub("^special:", "")))) end
end })
