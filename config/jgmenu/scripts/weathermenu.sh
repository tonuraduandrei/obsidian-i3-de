#!/usr/bin/env bash

jgmenu --simple << 'EOF'
[W] Open Full Forecast,kitty --class 'floatingfloat' -e linecast weather
[R] Open Radar Map,kitty --class 'floatingfloat' -e linecast radar
^sep()
[~] Refresh Bar Weather,rm -f /tmp/i3_weather_cache && pkill -RTMIN+14 i3blocks
EOF

