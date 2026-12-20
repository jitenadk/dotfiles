-- Hyprland starts here. Each file below has one job; see docs/GUIDE.md.
local here = debug.getinfo(1, "S").source:match("^@(.*/)") or (os.getenv("HOME") .. "/.config/hypr/")
package.path = here .. "?.lua;" .. package.path

require("env")
require("look")
require("input")
require("rules")
require("keybinds")
require("autostart")
