#!/bin/bash
# Move the picture and sound between the laptop panel and the TV.
#
#   tv-toggle.sh          flip between them (the ThinkVantage button, `tv`)
#   tv-toggle.sh on       TV only
#   tv-toggle.sh off      laptop panel only
#
# The TV is whichever screen other than the laptop panel xrandr reports as
# connected, so it does not matter which HDMI port it is on, the laptop's or the
# dock's. autorandr's postswitch moves the sound (~/.bin/autorandr-audio.sh) and
# sets screen blanking and the touchscreen; autorandr runs it for `off`, and
# this script runs it by hand for `on`.

PANEL=LVDS-1
POSTSWITCH=~/.config/autorandr/postswitch

say() { echo "tv: $1" >&2; notify-send "TV" "$1" 2>/dev/null; }

panel_lit() { xrandr --listactivemonitors | grep -qw "$PANEL"; }

tv_on() {
  # --query re-reads the ports, so a TV plugged in since the last change shows.
  local query tv outputs mode args=()
  query=$(xrandr --query)
  tv=$(awk -v p="$PANEL" '$2 == "connected" && $1 != p { print $1; exit }' <<<"$query")
  [ -n "$tv" ] || { say "No TV connected"; return 1; }

  # 1920x1080 at 60 Hz where the TV offers it (the old profile's mode),
  # otherwise its preferred mode.
  if awk -v o="$tv" '$1 == o { f = 1; next } /^[^ ]/ { f = 0 }
                     f && $1 == "1920x1080" { found = 1 } END { exit !found }' <<<"$query"; then
    mode=(--mode 1920x1080 --rate 60)
  else
    mode=(--auto)
  fi

  # Everything except the TV off, the laptop panel included.
  for o in $(awk '$2 == "connected" || $2 == "disconnected" { print $1 }' <<<"$query"); do
    [ "$o" = "$tv" ] || args+=(--output "$o" --off)
  done

  xrandr --output "$tv" "${mode[@]}" --pos 0x0 --primary "${args[@]}" || { say "xrandr could not switch to $tv"; return 1; }
  AUTORANDR_CURRENT_PROFILE=tv "$POSTSWITCH"
  echo "tv: on ($tv)"
}

tv_off() {
  autorandr --load mobile && echo "tv: off (laptop panel)"
}

case "${1:-toggle}" in
  on)     tv_on ;;
  off)    tv_off ;;
  toggle) if panel_lit; then tv_on; else tv_off; fi ;;
  *)      echo "usage: tv-toggle.sh [on|off|toggle]" >&2; exit 2 ;;
esac
