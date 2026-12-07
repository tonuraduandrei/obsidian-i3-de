#!/usr/bin/env bash
SLOT=$1
# Read pinned .desktop apps in order from tint2rc
APPS=($(grep '^launcher_item_app' ~/.config/tint2/tint2rc | cut -d'=' -f2 | xargs))
TARGET_DESKTOP="${APPS[$((SLOT-1))]}"

if [ -n "$TARGET_DESKTOP" ]; then
    APP_NAME=$(basename "$TARGET_DESKTOP" .desktop | cut -d"-" -f1)
    # Focus existing window if open, otherwise launch the app
    if wmctrl -lx | grep -iq "$APP_NAME"; then
        wmctrl -xa "$APP_NAME"
    else
        gtk-launch "$APP_NAME" &
    fi
else
    # Fallback: focus Nth open window dynamically
    WIN_ID=$(wmctrl -l | awk -v n="$SLOT" 'NR==n {print $1}')
    [ -n "$WIN_ID" ] && wmctrl -ia "$WIN_ID"
fi
