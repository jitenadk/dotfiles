#!/usr/bin/env bash
# record.sh screen|sound|area   Run it again to stop. Saves to Videos/Recordings
if pkill -INT -f '^gpu-screen-recorder '; then
    notify-send -a Recorder "Recording saved" "In Videos/Recordings"
    exit
fi
dir="$(xdg-user-dir VIDEOS)/Recordings"
mkdir -p "$dir"
args=(-f 60 -o "$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4")
monitor="$(hyprctl monitors -j | jq -r '.[] | select(.focused).name')"
case "$1" in
    area)  area="$(slurp -f '%wx%h+%x+%y')" || exit 0; args+=(-w region -region "$area") ;;
    sound) args+=(-w "$monitor" -a default_output) ;;
    *)     args+=(-w "$monitor") ;;
esac
notify-send -a Recorder "Recording started" "Press the same keys to stop"
gpu-screen-recorder "${args[@]}" || notify-send -u critical -a Recorder "Recording failed"
