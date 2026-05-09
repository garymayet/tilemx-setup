#!/bin/sh
# Help overlay toggle for nwg-wrapper
if pgrep -f "nwg-wrapper.*help" >/dev/null 2>&1; then
    pkill -f "nwg-wrapper.*help"
else
    swaymsg exec "$help_menu"
fi
