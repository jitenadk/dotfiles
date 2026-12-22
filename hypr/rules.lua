-- How particular windows behave. To find a window's class: hyprctl clients
local s = require("settings")

local function rule(field, names, effects)
    for _, name in ipairs(names) do
        local r = { match = { [field] = name } }
        for k, v in pairs(effects) do r[k] = v end
        hl.window_rule(r)
    end
end

-- Slightly see-through, except these and anything fullscreen
hl.window_rule({ match = { fullscreen = false }, opacity = s.opacity .. " override" })
rule("class", {
    "foot", "org.quickshell", "feh|imv|swappy|mpv|vlc",
    "krita|gimp|inkscape|darktable", "resolve|kdenlive|shotcut|blender|godot",
}, { opaque = true })

-- Floating
hl.window_rule({ match = { float = true, xwayland = false }, center = true })
rule("class", { "org.quickshell", "yad|zenity", "wev", "feh|imv|swappy", "blueman-manager" }, { float = true })
rule("title", { "File (Operation|Upload)( Progress)?", ".* Properties", 'Rename ".*"' }, { float = true })
local medium = { float = true, center = true, size = "(monitor_w*0.6) (monitor_h*0.7)" }
rule("title", { "(Select|Open)( a)? (File|Folder)(s)?", "Save As" }, medium)
rule("class", { "org.pulseaudio.pavucontrol|com.saivert.pwvucontrol", "nwg-look" }, medium)

-- Picture in picture: small, bottom right, on every workspace
hl.window_rule({
    match = { title = "Picture(-| )in(-| )[Pp]icture" },
    float = true, pin = true, keep_aspect_ratio = true,
    size  = "(monitor_w*0.25) (monitor_h*0.25)",
    move  = "(monitor_w*0.98-window_w) (monitor_h*0.97-window_h)",
})

-- Games: no transparency, and the screen stays on
rule("class", { "steam_app_[0-9]+", "steam_app_default", "gamescope" },
    { opaque = true, immediate = true, idle_inhibit = "always" })
hl.window_rule({ match = { class = "steam", title = "Friends List" }, float = true })

-- Small X11 popups look wrong with effects
hl.window_rule({ match = { xwayland = true, title = "win[0-9]+" }, no_blur = true, no_shadow = true, opaque = true })

-- Apps that live on a hidden workspace (their shortcuts are in keybinds.lua)
rule("class", { "btop" }, { workspace = "special:sysmon" })
rule("class", { "Spotify|feishin|Cider" }, { workspace = "special:music" })
rule("class", { "discord|vesktop|equibop|whatsapp" }, { workspace = "special:chat" })
rule("class", { "todoist|Todoist" }, { workspace = "special:todo" })

-- Wider gaps when a workspace has one window (the shell sets them again in gaps.lua)
hl.workspace_rule({ workspace = "w[tv1]s[false]", gaps_out = s.gaps_single })
hl.workspace_rule({ workspace = "f[1]s[false]", gaps_out = s.gaps_single })

-- The shell animates itself, so Hyprland shouldn't
hl.layer_rule({ match = { namespace = "myshell.*" }, no_anim = true })
-- Frosted glass behind the islands and panels (only where they are at least 40% solid)
hl.layer_rule({ match = { namespace = "^myshell$" }, blur = true, ignore_alpha = 0.4 })
hl.layer_rule({ match = { namespace = "selection|hyprpicker" }, no_anim = true })
