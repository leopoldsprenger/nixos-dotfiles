#!/usr/bin/env bash
# screenshot [region|full]
set -uo pipefail

DIR="${SCREENSHOT_DIR:-$HOME/Pictures/Screenshots}"
mkdir -p "$DIR"
file="$DIR/$(date +%Y-%m-%d_%H-%M-%S).png"

case "${1:-region}" in
region)
  geometry="$(slurp -d)" || exit 0
  grim -g "$geometry" "$file" || exit 1
  ;;
full) grim "$file" || exit 1 ;;
*) echo "usage: screenshot [region|full]" >&2; exit 1 ;;
esac

wl-copy --type image/png <"$file"
notify-send -a Screenshot -i "$file" "Screenshot saved" "$file"
