local s = require("settings")

local vars = {
    XCURSOR_THEME                       = s.cursor,
    XCURSOR_SIZE                        = s.cursor_size,
    QT_QPA_PLATFORM                     = "wayland;xcb",
    QT_QPA_PLATFORMTHEME                = "qtengine",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = 1,
    GDK_BACKEND                         = "wayland,x11",
    SDL_VIDEODRIVER                     = "wayland,x11,windows",
    ELECTRON_OZONE_PLATFORM_HINT        = "auto",
    _JAVA_AWT_WM_NONREPARENTING         = 1,
    XDG_CURRENT_DESKTOP                 = "Hyprland",
    XDG_SESSION_DESKTOP                 = "Hyprland",
    XDG_SESSION_TYPE                    = "wayland",
}
for name, value in pairs(vars) do hl.env(name, tostring(value)) end
