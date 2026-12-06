#!/usr/bin/env bash
LOCK="/tmp/nemo_key.lock"
if [ -f "$LOCK" ] && [ $(( $(date +%s) - $(stat -c %Y "$LOCK") )) -lt 1 ]; then
    exit 0
fi
touch "$LOCK"
exec nemo
