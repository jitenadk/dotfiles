#!/usr/bin/env bash
# screenshot.sh screen|area|area-live|edit   Saves to Pictures/Screenshots and copies it.
# "area" and "edit" freeze the screen while you choose; "area-live" doesn't.
set -e
dir="$(xdg-user-dir PICTURES)/Screenshots"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
mkdir -p "$dir"
pick() {
    if [ "$1" = live ]; then slurp; return; fi
    hyprpicker -r -z >/dev/null 2>&1 & local freeze=$!
    sleep 0.15
    local area; area="$(slurp)" || { kill $freeze; return 1; }
    kill $freeze
    echo "$area"
}
case "$1" in
    area|edit) area="$(pick)" || exit 0; grim -g "$area" "$file" ;;
    area-live) area="$(pick live)" || exit 0; grim -g "$area" "$file" ;;
    *)         grim "$file" ;;
esac
if [ "$1" = edit ]; then exec swappy -f "$file"; fi
wl-copy --type image/png < "$file"
notify-send -a Screenshot -i "$file" "Screenshot copied" "${file/#$HOME/\~}"
