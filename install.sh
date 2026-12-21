#!/usr/bin/env bash
# ./install.sh          use these dotfiles (anything they replace is kept)
# ./install.sh --undo   put back what was there before
set -e
repo="$(dirname "$(realpath "$0")")"
c="${XDG_CONFIG_HOME:-$HOME/.config}"
# what in the repo  ->  where it goes
links=(
    "hypr                          $c/hypr"
    "foot                          $c/foot"
    "fastfetch                     $c/fastfetch"
    "fish/config.fish              $c/fish/config.fish"
    "fish/functions/fish_greeting.fish $c/fish/functions/fish_greeting.fish"
)
undo=false; [ "$1" = --undo ] && undo=true

for pair in "${links[@]}"; do
    read -r from to <<< "$pair"
    from="$repo/$from"; backup="$to.before-dotfiles"
    if $undo; then
        if [ -L "$to" ] && [ "$(realpath -m "$to")" = "$from" ]; then
            rm "$to"
            [ -e "$backup" ] || [ -L "$backup" ] && mv "$backup" "$to"
            echo "restored $to"
        fi
        continue
    fi
    if [ "$(realpath -m "$to")" = "$from" ]; then echo "already linked: $to"; continue; fi
    if [ -e "$to" ] || [ -L "$to" ]; then
        if [ -e "$backup" ] || [ -L "$backup" ]; then echo "skipped $to: $backup already exists"; continue; fi
        mv "$to" "$backup"
    fi
    mkdir -p "$(dirname "$to")"
    ln -s "$from" "$to"
    echo "linked $to"
done

if $undo; then echo "Done. Log out and in again."; exit; fi
# foot reads this before the shell has first written it
state="${XDG_STATE_HOME:-$HOME/.local/state}/myshell"
mkdir -p "$state"; [ -e "$state/foot-colors.ini" ] || : > "$state/foot-colors.ini"
echo "Done. Log out and in again to start it. Undo with: $0 --undo"
echo "Don't run 'caelestia update' while this is installed: it would write into this repo."
