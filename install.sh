#!/usr/bin/env bash
# ./install.sh          use this Hyprland config (the old one is kept)
# ./install.sh --undo   go back to the old one
set -e
repo="$(dirname "$(realpath "$0")")"
target="$HOME/.config/hypr"
backup="$HOME/.config/hypr.before-dotfiles"

if [ "$1" = --undo ]; then
    [ -L "$target" ] && [ -d "$backup" ] || { echo "Nothing to undo."; exit 1; }
    rm "$target"
    mv "$backup" "$target"
    echo "Old config is back. Log out and in again."
    exit
fi
if [ "$(realpath -m "$target")" = "$repo/hypr" ]; then echo "Already installed."; exit; fi
if [ -e "$target" ] || [ -L "$target" ]; then
    if [ -e "$backup" ]; then echo "$backup already exists; move it away first."; exit 1; fi
    mv "$target" "$backup"
    echo "Old config kept in $backup"
fi
mkdir -p "$HOME/.config"
ln -s "$repo/hypr" "$target"
echo "Installed. Log out and in again to start it."
echo "Don't run 'caelestia update' while this is installed: it would write into this repo."
