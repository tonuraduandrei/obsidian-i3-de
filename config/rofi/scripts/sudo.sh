#!/usr/bin/env bash

# --- Reusable Rofi Graphical Sudo Helper for Obsidian i3 DE ---
if [[ $# -lt 1 ]]; then
    echo "Usage: $0 [\"Message\"] <command> [args...]" >&2
    exit 1
fi

MESG="Administrator privileges required"
if [[ $# -gt 1 && ! -x "$(command -v "$1" 2>/dev/null)" ]]; then
    MESG="$1"
    shift
fi

# Give jgmenu / parent popup time to release X11 keyboard grab
sleep 0.15

# 1. Prompt password via themed Rofi
PASS=$(rofi -dmenu -password -p " Sudo" \
    -mesg "$MESG" \
    -theme-str 'window {width: 420px;} listview {enabled: false;}')

# Exit cleanly if user pressed Esc
[[ -z "$PASS" ]] && exit 1

# 2. Validate password before running command
if ! printf '%s\n' "$PASS" | sudo -S -v 2>/dev/null; then
    command -v notify-send &>/dev/null && notify-send -u critical "Obsidian Sudo" "Authentication failed: incorrect password."
    unset PASS
    exit 1
fi

unset PASS

# 3. Execute command with cached sudo ticket, then invalidate immediately
sudo "$@"
STATUS=$?
sudo -k
exit $STATUS

