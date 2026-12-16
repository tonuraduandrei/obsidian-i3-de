#!/bin/sh

SHOW_TIME=0
SELF="$HOME/.config/jgmenu/scripts/battery.sh"

BAT=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
[ -z "$BAT" ] && exit 0

THRESH_FILE="$BAT/charge_control_end_threshold"

case "$BLOCK_BUTTON" in
    1)
        setsid -f ~/.config/jgmenu/scripts/powerprofiles.sh >/dev/null 2>&1
        ;;
    2)
        if [ "$SHOW_TIME" = "1" ]; then
            sed -i 's/^SHOW_TIME=1/SHOW_TIME=0/' "$SELF"
            SHOW_TIME=0
        else
            sed -i 's/^SHOW_TIME=0/SHOW_TIME=1/' "$SELF"
            SHOW_TIME=1
        fi
        ;;
    3)
        if [ -w "$THRESH_FILE" ]; then
            cur=$(cat "$THRESH_FILE" 2>/dev/null)
            [ "${cur:-100}" -lt 100 ] && nxt=100 || nxt=80
            echo "$nxt" > "$THRESH_FILE" 2>/dev/null
        fi
        ;;
esac

PCT=$(cat "$BAT/capacity" 2>/dev/null || echo 0)
STATUS=$(cat "$BAT/status" 2>/dev/null || echo "Unknown")
THRESH=$(cat "$THRESH_FILE" 2>/dev/null)

# --- Low & Full / Threshold Battery Alerts ---
STATE_FILE="/tmp/obsidian-bat-state"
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

EN=$(cat "$BAT/energy_now" "$BAT/charge_now" 2>/dev/null | head -n 1)
EF=$(cat "$BAT/energy_full" "$BAT/charge_full" 2>/dev/null | head -n 1)
PW=$(cat "$BAT/power_now" "$BAT/current_now" 2>/dev/null | head -n 1)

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

