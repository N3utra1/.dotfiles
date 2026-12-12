#!/bin/bash
# TV mode: YouTube (kiosk Firefox) and Stremio, each full screen on its own
# workspace. $mod+t goes in and back out to where you were; $mod+Shift+t
# (tv-mode.sh swap) flips between YouTube and Stremio. Apps start on first use
# and keep running in the background after you leave.
YT=YouTube ST=Stremio
STATE="${XDG_RUNTIME_DIR:-/tmp}/tv-mode"   # line 1: workspace to return to, line 2: last TV workspace

current=$(i3-msg -t get_workspaces | jq -r '.[] | select(.focused).name')
[ -f "$STATE" ] && { read -r back; read -r last; } < "$STATE"
last=${last:-$YT}

running() { i3-msg -t get_tree | jq -e --arg c "$1" '.. | objects | select(.window_properties?.class? | ascii_downcase? == $c)' >/dev/null; }

open() {  # switch to TV workspace $1, starting its app if needed
  i3-msg -q "workspace $1"
  case $1 in
    $YT) running tv-youtube || firefox --class tv-youtube --profile ~/.mozilla/firefox/tv-kiosk --no-remote --kiosk https://www.youtube.com/tv & ;;
    $ST) running stremio || flatpak run com.stremio.Stremio & ;;
  esac
  printf '%s\n%s\n' "$back" "$1" > "$STATE"
}

if [ "$1" = swap ]; then
  case $current in $YT) open $ST ;; $ST) open $YT ;; esac   # no-op outside TV mode
elif [ "$current" = $YT ] || [ "$current" = $ST ]; then
  i3-msg -q "workspace ${back:-1}"
  printf '%s\n%s\n' "$back" "$current" > "$STATE"
else
  back=$current
  open "$last"
fi
