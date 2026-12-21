#!/usr/bin/env bash
# record.sh screen|sound|area   Run it again to stop. Saves to Videos/Recordings
# Tells the shell when recording starts and stops, for the bar's stop button.
shell() { qs -p "$(dirname "$(realpath "$0")")/../../shell" ipc call recording "$1" >/dev/null 2>&1 || true; }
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
notify-send -a Recorder "Recording started" "Press the same keys, or the stop button on the bar"
shell started
gpu-screen-recorder "${args[@]}" || notify-send -u critical -a Recorder "Recording failed"
shell stopped
