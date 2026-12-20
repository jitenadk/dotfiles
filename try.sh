#!/usr/bin/env bash
# Run this shell in place of Caelestia. Ctrl+C brings Caelestia back.
dir="$(dirname "$(realpath "$0")")/shell"
restore() { caelestia shell -d >/dev/null 2>&1; echo "Caelestia is back."; }
trap restore EXIT
trap 'exit 130' INT TERM HUP
caelestia shell -k
qs -p "$dir"
