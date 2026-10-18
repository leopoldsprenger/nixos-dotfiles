#!/usr/bin/env bash
# wallpaper — switch wallpapers from resources/wallpapers and re-theme the whole
# system with matugen.
#
#   wallpaper set <file>   apply a specific image
#   wallpaper next|prev    cycle alphabetically through the directory
#   wallpaper random       pick a random one
#   wallpaper pick         rofi grid with thumbnails
#   wallpaper restore      re-apply the last wallpaper (run at login)
#   wallpaper theme        re-render the matugen templates for the current wallpaper
#   wallpaper init         like theme, but never touches the wallpaper daemon
#   wallpaper current|list
#
# Env: WALLPAPER_DIR, WALLPAPER_MODE (dark|light), WALLPAPER_SCHEME
#      (matugen scheme type), WALLPAPER_TRANSITION (awww transition type)
set -uo pipefail

WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/dotfiles/resources/wallpapers}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/wallpaper"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper"
CURRENT="$STATE_DIR/current" # symlink to the active image (also used by the lock screen)
DEFAULT_NAME="green-blue-teal-bridge.jpg"
MODE="${WALLPAPER_MODE:-dark}"
SCHEME="${WALLPAPER_SCHEME:-scheme-content}"
TRANSITION="${WALLPAPER_TRANSITION:-fade}"

mkdir -p "$STATE_DIR" "$CACHE_DIR/thumbs"

die() {
  echo "wallpaper: $*" >&2
  exit 1
}

list_images() {
  find -L "$WALLPAPER_DIR" -maxdepth 1 -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) |
    LC_ALL=C sort
}

current_image() {
  readlink -f "$CURRENT" 2>/dev/null || true
}

# WALLPAPER_NO_HOOKS=1 renders the files but skips every post_hook (used by
# `init`, which runs outside a graphical session).
generate_theme() {
  local cfg="$HOME/.config/matugen/config.toml" tmp="" args=()
  if [ "${WALLPAPER_NO_HOOKS:-0}" = 1 ]; then
    tmp="$(mktemp)"
    grep -v '^post_hook' "$cfg" >"$tmp"
    args=(-c "$tmp")
  fi
  matugen -q "${args[@]}" image "$1" -m "$MODE" -t "$SCHEME" --source-color-index 0 ||
    echo "wallpaper: matugen failed for $1" >&2
  [ -z "$tmp" ] || rm -f "$tmp"
}
ensure_daemon() {
  awww query >/dev/null 2>&1 && return 0
  setsid -f awww-daemon >/dev/null 2>&1
  for _ in $(seq 1 50); do
    awww query >/dev/null 2>&1 && return 0
    sleep 0.1
  done
  return 1
}

apply_image() {
  ensure_daemon || die "awww-daemon is not running"
  awww img "$1" --transition-type "$TRANSITION" --transition-duration 0.8 ||
    echo "wallpaper: awww failed for $1" >&2
}

link_current() {
  ln -sfn "$1" "$CURRENT"
}

set_wallpaper() {
  local img
  img="$(realpath -- "$1" 2>/dev/null)" || die "no such file: $1"
  [ -f "$img" ] || die "not a file: $1"
  link_current "$img"
  apply_image "$img"
  generate_theme "$img"
}

initial_image() {
  local img
  img="$(current_image)"
  [ -f "$img" ] && { echo "$img"; return; }
  img="$WALLPAPER_DIR/$DEFAULT_NAME"
  [ -f "$img" ] && { echo "$img"; return; }
  list_images | head -n 1
}

step() {
  local imgs n idx i cur
  mapfile -t imgs < <(list_images)
  n=${#imgs[@]}
  [ "$n" -gt 0 ] || die "no images in $WALLPAPER_DIR"
  cur="$(current_image)"
  idx=-1
  for i in "${!imgs[@]}"; do
    if [ "$(realpath -- "${imgs[$i]}")" = "$cur" ]; then
      idx=$i
      break
    fi
  done
  if [ "$idx" -lt 0 ]; then
    idx=0
  else
    idx=$(((idx + $1 + n) % n))
  fi
  set_wallpaper "${imgs[$idx]}"
}

random_wallpaper() {
  local cur img
  cur="$(current_image)"
  img="$(list_images | grep -vxF "$cur" | shuf -n 1)"
  [ -n "$img" ] || img="$(list_images | shuf -n 1)"
  [ -n "$img" ] || die "no images in $WALLPAPER_DIR"
  set_wallpaper "$img"
}

thumb_path() {
  printf '%s/thumbs/%s-%s.jpg' "$CACHE_DIR" "$(basename -- "$1")" "$(stat -c %Y -- "$1")"
}

make_thumb() {
  local t
  t="$(thumb_path "$1")"
  [ -s "$t" ] ||
    magick "$1[0]" -thumbnail 480x270^ -gravity center -extent 480x270 -quality 80 "$t" 2>/dev/null
}

pick() {
  local imgs f name sel cur
  mapfile -t imgs < <(list_images)
  [ "${#imgs[@]}" -gt 0 ] || die "no images in $WALLPAPER_DIR"

  export -f make_thumb thumb_path
  export CACHE_DIR
  printf '%s\0' "${imgs[@]}" | xargs -0 -n 1 -P 4 bash -c 'make_thumb "$1"' _

  cur="$(basename -- "$(current_image)")"
  sel="$(
    for f in "${imgs[@]}"; do
      name="$(basename -- "$f")"
      printf '%s\0icon\x1f%s\n' "$name" "$(thumb_path "$f")"
    done | rofi -dmenu -i -show-icons -p "Wallpaper" -select "$cur" \
      -theme "$HOME/.config/rofi/wallpaper.rasi"
  )" || exit 0
  [ -n "$sel" ] || exit 0
  set_wallpaper "$WALLPAPER_DIR/$sel"
}

case "${1:-}" in
set) [ -n "${2:-}" ] || die "usage: wallpaper set <file>"; set_wallpaper "$2" ;;
next) step 1 ;;
prev) step -1 ;;
random) random_wallpaper ;;
pick) pick ;;
restore)
  img="$(initial_image)"
  [ -n "$img" ] || die "no images in $WALLPAPER_DIR"
  set_wallpaper "$img"
  ;;
theme)
  img="$(initial_image)"
  [ -n "$img" ] || die "no images in $WALLPAPER_DIR"
  link_current "$img"
  generate_theme "$img"
  ;;
init)
  img="$(initial_image)"
  [ -n "$img" ] || die "no images in $WALLPAPER_DIR"
  link_current "$img"
  WALLPAPER_NO_HOOKS=1 generate_theme "$img"
  ;;
current) current_image ;;
list) list_images ;;
*) die "usage: wallpaper {set <file>|next|prev|random|pick|restore|theme|init|current|list}" ;;
esac
