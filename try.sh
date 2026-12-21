#!/usr/bin/env bash
# Run this shell in place of Caelestia, without installing anything.
# Its keys (hypr/shellbinds.lua) replace Caelestia's while it runs.
# Ctrl+C puts Caelestia and its keys back.
repo="$(dirname "$(realpath "$0")")"
restore() {
    hyprctl reload >/dev/null          # Caelestia's own keys again
    caelestia shell -d >/dev/null 2>&1
    echo "Caelestia is back."
}
trap restore EXIT
trap 'exit 130' INT TERM HUP
caelestia shell -k
hyprctl eval "dofile('$repo/hypr/shellbinds.lua')" >/dev/null && echo "The shell's keys are on until you press Ctrl+C."
qs -p "$repo/shell"
