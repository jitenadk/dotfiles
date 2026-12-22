-- The things you'll change most often. Save the file and Hyprland reloads.
local home = os.getenv("HOME")

return {
    -- Apps
    terminal      = "foot",
    browser       = "brave",
    editor        = "codium",
    files         = "dolphin",
    audio         = "pwvucontrol",

    -- Look
    gaps_in       = 5,
    gaps_out      = 10,
    gaps_single   = 20,    -- when a workspace has only one window
    bar_gap       = 5,     -- between the bar and the windows (the shell sets it: gaps.lua)
    rounding      = 12,
    border        = 0,
    opacity       = 0.95,
    blur          = true,
    accent        = "b4befe",
    surface       = "313244",
    on_accent     = "1e1e2e",

    -- Input
    keyboard      = "us",
    natural_scroll = false,
    touchpad_speed = 0.3,  -- scrolling

    cursor        = "sweet-cursors",
    cursor_size   = 24,
    volume_step   = 10,

    -- Where things are
    shell         = home .. "/dotfiles/shell",
    scripts       = home .. "/dotfiles/hypr/scripts",
}
