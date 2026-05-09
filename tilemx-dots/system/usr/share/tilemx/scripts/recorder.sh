#!/bin/sh
# Screen recorder — grim + wf-recorder + slurp
AUDIO=""
[ "$1" = "audio" ] && AUDIO="--audio"

GEOM=$(slurp -d 2>/dev/null)
[ -z "$GEOM" ] && exit 0

FILE="$HOME/Videos/tilemx-$(date +%Y%m%d-%H%M%S).mp4"
mkdir -p "$HOME/Videos"

# Signal waybar that recording started
pkill -RTMIN+1 waybar 2>/dev/null || true

wf-recorder $AUDIO -g "$GEOM" -f "$FILE"
