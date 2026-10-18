#!/usr/bin/env bash
# files [root] — fuzzy file/folder search with fd + rofi, then open the result.
set -uo pipefail

ROOT="${1:-$HOME}"
THEME="$HOME/.config/rofi/launcher.rasi"
# Kept from the old setup: kitty needs software rendering inside the VMs.
TERMINAL=(env LIBGL_ALWAYS_SOFTWARE=1 kitty)

sel="$(
  fd . "$ROOT" --hidden --follow \
    --exclude .git --exclude node_modules --exclude .cache --exclude .direnv \
    --exclude __pycache__ --exclude .mozilla --exclude .local/share/Trash 2>/dev/null |
    sed "s|^$HOME/|~/|" |
    rofi -dmenu -i -p "Find" -theme "$THEME"
)" || exit 0
[ -n "$sel" ] || exit 0

path="${sel/#\~\//$HOME/}"

if [ -d "$path" ]; then
  setsid -f thunar "$path" >/dev/null 2>&1
  exit 0
fi

case "$(file --brief --mime-type -- "$path")" in
application/pdf) setsid -f zathura "$path" >/dev/null 2>&1 ;;
text/* | application/json | application/x-shellscript | inode/x-empty)
  setsid -f "${TERMINAL[@]}" nvim "$path" >/dev/null 2>&1
  ;;
*) setsid -f xdg-open "$path" >/dev/null 2>&1 ;;
esac
