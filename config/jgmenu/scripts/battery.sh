#!/bin/sh

TIME_STATE="${XDG_RUNTIME_DIR:-/tmp}/obsidian-bat-showtime"
BAT=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
[ -z "$BAT" ] && exit 0

THRESH_FILE="$BAT/charge_control_end_threshold"

toggle_time() {
    if [ -f "$TIME_STATE" ]; then
        rm -f "$TIME_STATE"
    else
        : > "$TIME_STATE"
    fi
}

set_limit() {
    if [ -w "$THRESH_FILE" ]; then
        echo "$1" > "$THRESH_FILE" 2>/dev/null
    fi
}

# Handle direct subcommands from jgmenu
case "$1" in
    toggle-time)
        toggle_time
        pkill -RTMIN+10 i3blocks 2>/dev/null || true
        exit 0
        ;;
    set-limit)
        set_limit "$2"
        pkill -RTMIN+10 i3blocks 2>/dev/null || true
        exit 0
        ;;
esac

# Handle i3blocks mouse clicks
case "$BLOCK_BUTTON" in
    1)
        setsid -f "$HOME/.config/jgmenu/scripts/powerprofiles.sh" >/dev/null 2>&1
        ;;
    2)
        toggle_time
        ;;
    3)
        if [ -w "$THRESH_FILE" ]; then
            cur=$(tr -cd '0-9' < "$THRESH_FILE" 2>/dev/null)
            [ "${cur:-100}" -lt 100 ] && nxt=100 || nxt=80
            set_limit "$nxt"
        fi
        ;;
esac

[ -f "$TIME_STATE" ] && SHOW_TIME=1 || SHOW_TIME=0
PCT=$(tr -cd '0-9' < "$BAT/capacity" 2>/dev/null)
PCT="${PCT:-0}"
STATUS=$(cat "$BAT/status" 2>/dev/null || echo "Unknown")
THRESH=$(tr -cd '0-9' < "$THRESH_FILE" 2>/dev/null)

# --- Low & Full / Threshold Battery Alerts ---
STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/obsidian-bat-state"
LAST_STATE=$(cat "$STATE_FILE" 2>/dev/null)
LIMIT="${THRESH:-100}"

if [ "$STATUS" = "Discharging" ] && [ "$PCT" -le 15 ]; then
    if [ "$LAST_STATE" != "LOW" ]; then
        notify-send -u critical -a "BatteryAlert" \
            "Low Battery (${PCT}%)" \
            "<span foreground='#FF2A6D'><b>Plug in your charger soon.</b></span>"
        echo "LOW" > "$STATE_FILE"
    fi
elif [ "$STATUS" != "Discharging" ] && [ "$PCT" -ge "$LIMIT" ]; then
    if [ "$LAST_STATE" != "FULL" ]; then
        if [ "$LIMIT" -lt 100 ]; then
            MSG="Target charge limit (${LIMIT}%) reached."
        else
            MSG="Battery is fully charged."
        fi
        notify-send -u normal -a "BatteryAlert" \
            "Battery Charged (${PCT}%)" \
            "<span foreground='#C77DFF'><b>${MSG}</b></span>"
        echo "FULL" > "$STATE_FILE"
    fi
elif [ "$PCT" -gt 20 ] && [ "$PCT" -lt $((LIMIT - 2)) ]; then
    [ -n "$LAST_STATE" ] && rm -f "$STATE_FILE"
fi
# ---------------------------------------------

if [ -r "$BAT/energy_now" ] && [ -r "$BAT/power_now" ]; then
    EN=$(cat "$BAT/energy_now" 2>/dev/null)
    EF=$(cat "$BAT/energy_full" 2>/dev/null)
    PW=$(cat "$BAT/power_now" 2>/dev/null)
elif [ -r "$BAT/charge_now" ] && [ -r "$BAT/current_now" ]; then
    EN=$(cat "$BAT/charge_now" 2>/dev/null)
    EF=$(cat "$BAT/charge_full" 2>/dev/null)
    PW=$(cat "$BAT/current_now" 2>/dev/null)
else
    EN=0; EF=0; PW=0
fi

awk -v pct="$PCT" -v st="$STATUS" -v t="$THRESH" -v en="$EN" -v ef="$EF" -v pw="$PW" -v show_tm="$SHOW_TIME" '
BEGIN {
    pct += 0
    f = int((pct + 5) / 10)
    if (f > 10) f = 10
    if (f < 0) f = 0
    e = 10 - f

    bar = ""
    for (i = 0; i < f; i++) bar = bar "#"
    for (i = 0; i < e; i++) bar = bar "-"

    color = "#C77DFF"
    chg = ""
    tm = ""

    if (st == "Charging") {
        color = "#E0AAFF"
        chg = "+"
        if (show_tm == 1 && pw > 0 && ef > en) {
            mins = int(((ef - en) / pw) * 60)
            tm = sprintf(" %dh%02dm", int(mins / 60), mins % 60)
        }
    } else if (st == "Discharging") {
        if (pct <= 20) color = "#FF2A6D"
        if (show_tm == 1 && pw > 0 && en > 0) {
            mins = int((en / pw) * 60)
            tm = sprintf(" %dh%02dm", int(mins / 60), mins % 60)
        }
    }

    tag = (t != "" && t + 0 < 100) ? " (" t ")" : ""
    out = sprintf("BAT[%s]%d%%%s%s%s", bar, pct, chg, tag, tm)
    printf "%s\n%s\n%s\n", out, out, color
}'

