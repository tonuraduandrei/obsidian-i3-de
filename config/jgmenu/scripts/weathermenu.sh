#!/usr/bin/env bash

LINECAST="/home/radu/.local/bin/linecast"

cat <<EOF | jgmenu --simple
Full Forecast,kitty -- $LINECAST weather,weather-clear
Weather Radar,kitty -- $LINECAST radar,weather-showers
Interactive Map,kitty -- $LINECAST maps,mark-location
Moon Phase,kitty -- $LINECAST moon,weather-clear-night
EOF

