#!/bin/sh
# DnD toggle — returns dunst notification state
COUNT=$(dunstctl count is-paused 2>/dev/null || echo 0)
if [ "$COUNT" = "true" ]; then
    echo '{"text": "", "class": "paused"}'
else
    echo '{"text": "", "class": "active"}'
fi
