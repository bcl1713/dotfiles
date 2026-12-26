#!/usr/bin/env bash
# Preserve the existing media-key behavior and show its resulting value.
set -eu
case "${1:-}" in
  volume-up) wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+; kind=volume; target=@DEFAULT_AUDIO_SINK@ ;;
  volume-down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-; kind=volume; target=@DEFAULT_AUDIO_SINK@ ;;
  volume-mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; kind=volume; target=@DEFAULT_AUDIO_SINK@ ;;
  mic-mute) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle; kind=mic; target=@DEFAULT_AUDIO_SOURCE@ ;;
  brightness-up) brightnessctl -e4 -n2 set 5%+ >/dev/null; kind=brightness ;;
  brightness-down) brightnessctl -e4 -n2 set 5%- >/dev/null; kind=brightness ;;
  *) exit 2 ;;
esac
if [ "$kind" = brightness ]; then
  percent=$(brightnessctl -m info | awk -F, '{gsub(/%/, "", $4); print $4}')
  icon=brightness
else
  state=$(wpctl get-volume "$target")
  percent=$(printf '%s\n' "$state" | awk '{printf "%.0f", $2 * 100}')
  if [[ "$state" == *MUTED* ]]; then
    if [ "$kind" = mic ]; then icon=microphone-muted; else icon=volume-muted; fi
  elif [ "$kind" = mic ]; then icon=microphone; else icon=volume-high; fi
fi
case "$percent" in ''|*[!0-9]*) exit 1 ;; esac
shell_path=$(readlink -f /run/current-system/sw/share/omarchy/shell)
qs ipc -n -p "$shell_path" call -- osd show "{\"icon\":\"$icon\",\"value\":\"$percent\",\"progressText\":\"$percent%\"}" >/dev/null
