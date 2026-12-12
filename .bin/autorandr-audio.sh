#!/bin/bash
# Point PulseAudio at whichever HDMI port has a screen with audio (the TV on the
# dock), or back at the laptop speakers when there is none. Called by
# ~/.config/autorandr/postswitch after every profile change, so docking and
# undocking switch sound along with the screens.

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
CARD=alsa_card.pci-0000_00_1b.0
LOG=~/.cache/autorandr-audio.log

# The HDMI port only reports a screen once its output is on, which can lag the
# xrandr change by a few seconds.
hdmi=""
for _ in $(seq 10); do
  hdmi=$(pactl list cards | grep -oP 'output:hdmi-stereo(-extra\d)?(?=: .*available: yes)' | head -1)
  [ -n "$hdmi" ] && break
  [ "$AUTORANDR_CURRENT_PROFILE" = mobile ] && break
  sleep 1
done

# Keep the laptop mic as the input either way.
if [ -n "$hdmi" ]; then profile="$hdmi+input:analog-stereo"; else profile="output:analog-stereo+input:analog-stereo"; fi
pactl set-card-profile "$CARD" "$profile"

sink=$(pactl list short sinks | awk '/alsa_output.pci-0000_00_1b.0/ {print $2; exit}')
pactl set-default-sink "$sink"
for input in $(pactl list short sink-inputs | cut -f1); do
  pactl move-sink-input "$input" "$sink"
done
echo "$(date '+%F %T') ${AUTORANDR_CURRENT_PROFILE:-?} -> $profile ($sink)" >> "$LOG"
