#!/usr/bin/env bash
# powermenu — rofi session menu. Destructive actions ask for confirmation.
set -uo pipefail

THEME="$HOME/.config/rofi/powermenu.rasi"

# Nerd Font glyphs as raw UTF-8 bytes (independent of the locale).
LOCK=$'\xef\x80\xa3'
LOGOUT=$'\xef\x82\x8b'
SUSPEND=$'\xef\x86\x86'
REBOOT=$'\xef\x80\xa1'
SHUTDOWN=$'\xef\x80\x91'

confirm() {
  local answer
  answer="$(printf 'Yes\nNo\n' | rofi -dmenu -i -p "$1?" -theme "$THEME" \
    -theme-str 'listview { lines: 2; }')" || return 1
  [ "$answer" = "Yes" ]
}

choice="$(printf '%s  Lock\n%s  Logout\n%s  Suspend\n%s  Reboot\n%s  Shutdown\n' \
  "$LOCK" "$LOGOUT" "$SUSPEND" "$REBOOT" "$SHUTDOWN" |
  rofi -dmenu -i -p "Power" -theme "$THEME")" || exit 0

case "$choice" in
*Lock) swaylock -f ;;
*Logout)
  confirm "Log out" || exit 0
  mmsg dispatch quit || loginctl terminate-user "$USER"
  ;;
*Suspend)
  pgrep -x swaylock >/dev/null || swaylock -f
  systemctl suspend
  ;;
*Reboot) confirm "Reboot" && systemctl reboot ;;
*Shutdown) confirm "Shut down" && systemctl poweroff ;;
esac
