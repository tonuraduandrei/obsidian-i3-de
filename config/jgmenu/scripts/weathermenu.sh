#!/usr/bin/env bash
LINECAST="$HOME/.local/bin/linecast"

jgmenu --simple << EOF
[Open Full Forecast],kitty --class "LinecastFloat" -e "$LINECAST" weather
[Open Radar Map],kitty --class "LinecastFloat" -e "$LINECAST" radar
EOF

