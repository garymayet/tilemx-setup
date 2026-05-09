#!/bin/sh
# Volume OSD notification via dunst
VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}')
MUTED=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED && echo "muted" || echo "")
if [ "$MUTED" = "muted" ]; then
    dunstify -h string:x-dunst-stack-tag:volume "Volume" "Muted" -t 1500
else
    dunstify -h string:x-dunst-stack-tag:volume "Volume" "$VOL%" -h int:value:"$VOL" -t 1500
fi
