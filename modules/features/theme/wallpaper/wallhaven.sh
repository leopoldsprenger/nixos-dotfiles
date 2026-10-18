#!/usr/bin/env bash
# wallhaven [query] — search wallhaven.cc (SFW only), preview the results in
# rofi, download the chosen one into resources/wallpapers and apply it.
set -uo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/dotfiles/resources/wallpapers}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/wallhaven"
ATLEAST="${WALLHAVEN_ATLEAST:-1920x1080}"
mkdir -p "$CACHE/thumbs" "$WALLPAPER_DIR"

query="$*"
if [ -z "$query" ]; then
  query="$(rofi -dmenu -p "Wallhaven" -theme "$HOME/.config/rofi/launcher.rasi" \
    -theme-str 'listview { enabled: false; }' </dev/null)" || exit 0
fi

sorting="relevance"
[ -n "$query" ] || sorting="toplist"
encoded="$(printf '%s' "$query" | jq -sRr @uri)"

json="$(curl -fsSL \
  "https://wallhaven.cc/api/v1/search?q=${encoded}&categories=100&purity=100&sorting=${sorting}&atleast=${ATLEAST}")" || {
  notify-send -a wallhaven "Wallhaven" "Search failed (no network?)"
  exit 1
}

mapfile -t rows < <(printf '%s' "$json" | jq -r '.data[] | [.id, .path, .thumbs.small, .resolution] | @tsv')
if [ "${#rows[@]}" -eq 0 ]; then
  notify-send -a wallhaven "Wallhaven" "No results for \"$query\""
  exit 0
fi

for r in "${rows[@]}"; do
  IFS=$'\t' read -r id _ thumb _ <<<"$r"
  [ -s "$CACHE/thumbs/$id.jpg" ] || curl -fsSL "$thumb" -o "$CACHE/thumbs/$id.jpg" &
done
wait

sel="$(
  for r in "${rows[@]}"; do
    IFS=$'\t' read -r id _ _ res <<<"$r"
    printf '%s  %s\0icon\x1f%s\n' "$id" "$res" "$CACHE/thumbs/$id.jpg"
  done | rofi -dmenu -i -show-icons -p "Wallhaven" -theme "$HOME/.config/rofi/wallpaper.rasi"
)" || exit 0
[ -n "$sel" ] || exit 0
chosen="${sel%% *}"

for r in "${rows[@]}"; do
  IFS=$'\t' read -r id path _ _ <<<"$r"
  if [ "$id" = "$chosen" ]; then
    dest="$WALLPAPER_DIR/wallhaven-$id.${path##*.}"
    notify-send -a wallhaven "Wallhaven" "Downloading $id…"
    curl -fsSL "$path" -o "$dest" || {
      notify-send -a wallhaven "Wallhaven" "Download failed"
      exit 1
    }
    exec wallpaper set "$dest"
  fi
done
