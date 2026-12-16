#!/usr/bin/env bash

STATE_FILE="/tmp/obsidian-nightlight"
TEMP_WARM="3800"

# Hard-cap restore: reset gamma first so multiple i3 restarts never stack redness
if [ "$1" = "--restore" ]; then
    if [ -f "$STATE_FILE" ]; then
        redshift -m randr -x >/dev/null 2>&1
        redshift -m randr -O "$TEMP_WARM" >/dev/null 2>&1
    fi
    exit 0
fi

# Normal back-and-forth toggle
if [ -f "$STATE_FILE" ]; then
    redshift -m randr -x >/dev/null 2>&1
    rm -f "$STATE_FILE"
    notify-send -u low -i display "Night Light" "Off (6500K)"
else
    redshift -m randr -x >/dev/null 2>&1
    redshift -m randr -O "$TEMP_WARM" >/dev/null 2>&1
    touch "$STATE_FILE"
    notify-send -u low -i display "Night Light" "On (${TEMP_WARM}K)"
fi

