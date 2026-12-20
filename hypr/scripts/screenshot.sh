#!/usr/bin/env bash
# screenshot.sh screen|area|edit   Saves to Pictures/Screenshots and copies it
set -e
dir="$(xdg-user-dir PICTURES)/Screenshots"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
mkdir -p "$dir"
case "$1" in
    area|edit) area="$(slurp)" || exit 0; grim -g "$area" "$file" ;;
    *)         grim "$file" ;;
esac
if [ "$1" = edit ]; then exec swappy -f "$file"; fi
wl-copy --type image/png < "$file"
notify-send -a Screenshot -i "$file" "Screenshot copied" "${file/#$HOME/\~}"
