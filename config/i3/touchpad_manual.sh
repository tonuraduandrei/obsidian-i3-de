#!/bin/bash

TOUCHPAD_ID=$(xinput list --id-only "ASUF1200:00 2808:0203 Touchpad" 2>/dev/null)
STATE=$(xinput list-props "$TOUCHPAD_ID" | grep "Device Enabled" | awk '{print $NF}')

if [ "$STATE" -eq 1 ]; then
    xinput disable "$TOUCHPAD_ID"
    notify-send -u low -t 1500 "Touchpad" "Disabled"
else
    xinput enable "$TOUCHPAD_ID"
    notify-send -u low -t 1500 "Touchpad" "Enabled"
fi
