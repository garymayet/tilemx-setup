#!/bin/sh
# Brightness OSD notification via dunst
BRIGHT=$(brightnessctl -m | cut -d, -f4 | tr -d '%')
dunstify -h string:x-dunst-stack-tag:brightness "Brightness" "$BRIGHT%" -h int:value:"$BRIGHT" -t 1500
