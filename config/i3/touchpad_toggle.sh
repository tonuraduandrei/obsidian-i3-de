#!/bin/bash

TOUCHPAD_ID=$(xinput list --id-only "ASUF1200:00 2808:0203 Touchpad" 2>/dev/null)

if [ -z "$TOUCHPAD_ID" ]; then
    exit 1
fi

while true; do
    # Check if any external pointer is connected (ignoring internal ASUS/virtual devices)
    EXTERNAL_MOUSE=$(xinput list --short | grep "slave  pointer" | grep -vE "Virtual core XTEST pointer|ASUF1200:00 2808:0203|HID 1267:0103 Consumer Control|keyd virtual pointer" | wc -l)

    if [ "$EXTERNAL_MOUSE" -gt 0 ]; then
        xinput disable "$TOUCHPAD_ID"
    else
        xinput enable "$TOUCHPAD_ID"
    fi
    sleep 2
done
