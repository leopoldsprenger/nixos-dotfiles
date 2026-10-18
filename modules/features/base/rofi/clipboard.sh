#!/usr/bin/env bash
# clipboard [pick|wipe] — clipboard history (cliphist) in rofi.
set -uo pipefail

case "${1:-pick}" in
pick)
  sel="$(cliphist list | rofi -dmenu -i -p "Clipboard" \
    -theme "$HOME/.config/rofi/launcher.rasi")" || exit 0
  [ -n "$sel" ] || exit 0
  printf '%s\n' "$sel" | cliphist decode | wl-copy
  ;;
wipe) cliphist wipe ;;
*) echo "usage: clipboard [pick|wipe]" >&2; exit 1 ;;
esac
