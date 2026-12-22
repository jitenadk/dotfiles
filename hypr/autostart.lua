-- Runs once when you log in
local s = require("settings")

hl.on("hyprland.start", function()
    for _, command in ipairs({
        "gnome-keyring-daemon --start --components=secrets",
        "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1", -- password prompts
        "wl-paste --type text --watch cliphist store",               -- clipboard history
        "wl-paste --type image --watch cliphist store",
        "hypridle",                                                  -- lock and screen off
        "mpris-proxy",                                               -- Bluetooth headset buttons
        "trash-empty -f 30",                                         -- delete trash older than 30 days
        "hyprctl setcursor " .. s.cursor .. " " .. s.cursor_size,
        "gsettings set org.gnome.desktop.interface cursor-theme " .. s.cursor,
        "gsettings set org.gnome.desktop.interface cursor-size " .. s.cursor_size,
        "qs -n -p " .. s.shell,
    }) do hl.exec_cmd(command) end
end)
