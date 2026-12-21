#!/usr/bin/env python3
"""Writes docs/KEYS.md from the keys Hyprland has right now.

Run it after adding or changing a key in hypr/keybinds.lua or hypr/shellbinds.lua:
    python3 ~/dotfiles/docs/make-keys.py
It reads `hyprctl binds -j`, so the keys must be loaded (save the file, or press
"Load the keys again" in Settings > Keys). Keys without text are left out.
Extra arguments go to hyprctl, e.g. `-i 1` for another Hyprland instance.
"""
import json
import pathlib
import re
import subprocess
import sys

NAMES = {
    "mouse:272": "Left drag", "mouse:273": "Right drag", "mouse_down": "Scroll down", "mouse_up": "Scroll up",
    "Return": "Enter", "Slash": "/", "Period": ".", "Comma": ",", "Minus": "-", "Equal": "=",
    "Backslash": "\\", "bracketleft": "[", "bracketright": "]", "Page_Down": "PgDn", "Page_Up": "PgUp",
    "Escape": "Esc", "Print": "PrtSc", "Delete": "Del", "Backspace": "Backspace", "TAB": "Tab",
    "left": "←", "right": "→", "up": "↑", "down": "↓", "Left": "←", "Right": "→", "Up": "↑", "Down": "↓",
}
MEDIA = {"AudioRaiseVolume": "Volume up", "AudioLowerVolume": "Volume down", "AudioMute": "Mute",
         "AudioMicMute": "Mic mute", "MonBrightnessUp": "Brightness up", "MonBrightnessDown": "Brightness down",
         "AudioPlay": "Play", "AudioPause": "Pause", "AudioNext": "Next", "AudioPrev": "Previous", "AudioStop": "Stop"}
MODS = [(64, "SUPER"), (4, "CTRL"), (8, "ALT"), (1, "SHIFT")]


def key_name(k):
    if k in NAMES:
        return NAMES[k]
    if k.startswith("XF86"):  # media keys
        return MEDIA.get(k[4:], k[4:]) + " key"
    return k.upper() if len(k) == 1 else k


def main():
    binds = json.loads(subprocess.run(["hyprctl", *sys.argv[1:], "binds", "-j"],
                                      capture_output=True, text=True, check=True).stdout)
    groups, top = {}, []
    for b in binds:
        d = b.get("description") or ""
        if b.get("submap") or not d:
            continue
        group, _, what = d.partition(" · ") if " · " in d else ("Other", "", d)
        star = what.startswith("★ ")
        what = what.removeprefix("★ ")
        key = key_name(b["key"])
        if re.fullmatch(r"\d", b["key"]) and re.search(r"\d+", what):
            what, key = re.sub(r"\d+", "1 to 10", what, count=1), "1…0"
        combo = " + ".join([m for bit, m in MODS if b["modmask"] & bit] + [key])
        rows = groups.setdefault(group, {})
        row = rows.setdefault(what, {"star": False, "combos": []})
        if combo not in row["combos"]:
            row["combos"].append(combo)
        if star and not row["star"]:
            row["star"] = True
            top.append((what, row))

    out = ["# Keys", "",
           "Every key, made from what Hyprland has loaded by `docs/make-keys.py`.",
           "`SUPER + /` shows the same list on screen, with search.", "",
           "Where they are set: `hypr/shellbinds.lua` (anything using the shell: panels, sound,",
           "brightness, music, screenshots, lock) and `hypr/keybinds.lua` (apps, windows, workspaces).",
           "How to add or change one: [GUIDE.md](GUIDE.md#keys).", ""]

    def table(title, items):
        out.extend([f"## {title}", "", "| Keys | Does |", "|---|---|"])
        for what, row in items:
            keys = " or ".join(f"`{c}`" for c in row["combos"])
            out.append(f"| {keys} | {what} |")
        out.append("")

    if top:
        table("Most used", top)
    for name, rows in groups.items():
        table(name, rows.items())
    path = pathlib.Path(__file__).with_name("KEYS.md")
    path.write_text("\n".join(out))
    print(f"Wrote {path}: {sum(len(r) for r in groups.values())} keys in {len(groups)} sections")


if __name__ == "__main__":
    main()
