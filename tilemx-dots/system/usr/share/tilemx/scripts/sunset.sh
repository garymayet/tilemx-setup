#!/bin/sh
# wlsunset toggle
if pgrep wlsunset >/dev/null 2>&1; then
    pkill wlsunset
    echo '{"text": ""}'
else
    wlsunset -l 19.4 -L -99.1 &
    echo '{"text": ""}'
fi
