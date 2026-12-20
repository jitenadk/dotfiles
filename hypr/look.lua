local s = require("settings")
local accent, surface = "rgb(" .. s.accent .. ")", "rgb(" .. s.surface .. ")"

-- Any monitor: best mode, placed automatically
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.config({
    general = {
        layout      = "dwindle",
        gaps_in     = s.gaps_in,
        gaps_out    = s.gaps_out,
        border_size = s.border,
        col         = { active_border = accent, inactive_border = surface },
    },
    dwindle = { preserve_split = true },
    decoration = {
        rounding = s.rounding,
        blur     = { enabled = s.blur, size = 8, passes = 1, popups = true, ignore_opacity = true },
        shadow   = { enabled = true, range = 15, render_power = 4, color = "rgba(00000055)" },
    },
    group = {
        col = { border_active = accent, border_inactive = surface },
        groupbar = {
            font_family    = "Rubik",
            font_size      = 13,
            height         = 25,
            gradients      = true,
            indicator_height = 0,
            text_color     = "rgb(" .. s.on_accent .. ")",
            text_color_inactive = "rgb(ffffff)",
            col            = { active = accent, inactive = surface },
        },
    },
    misc = {
        disable_hyprland_logo      = true,
        force_default_wallpaper    = 0,
        focus_on_activate          = true,
        middle_click_paste         = false,
        allow_session_lock_restore = true,  -- lets a crashed lock screen be restarted
        mouse_move_enables_dpms    = true,
        key_press_enables_dpms     = true,
    },
    animations = { enabled = true },
})

-- Curves: the two points of a bezier. Try your own at https://cubic-bezier.com
hl.curve("enter", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1 } } })
hl.curve("leave", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("move",  { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })

-- speed is in tenths of a second, so a smaller number is faster
local function animate(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed, bezier = curve, style = style })
end
animate("windowsIn", 5, "enter")
animate("windowsOut", 3, "leave")
animate("windowsMove", 6, "move")
animate("workspaces", 5, "move")
animate("specialWorkspace", 4, "enter", "slidefadevert 15%")
animate("layersIn", 5, "enter", "slide")
animate("layersOut", 4, "leave", "slide")
animate("fade", 6, "move")
animate("border", 6, "move")
