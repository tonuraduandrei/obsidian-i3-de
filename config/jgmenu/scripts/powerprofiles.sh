#!/usr/bin/env sh

pkill -x jgmenu 2>/dev/null || true

BAT=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
THRESH_FILE="$BAT/charge_control_end_threshold"
BAT_SCRIPT="$HOME/.config/jgmenu/scripts/battery.sh"
TIME_STATE="${XDG_RUNTIME_DIR:-/tmp}/obsidian-bat-showtime"

# Handle profile selection cleanly without nested jgmenu quotes
if [ "$1" = "set-profile" ] && [ -n "$2" ]; then
    powerprofilesctl set "$2" 2>/dev/null
    pkill -RTMIN+10 i3blocks 2>/dev/null || true
    exit 0
fi

SELF="$HOME/.config/jgmenu/scripts/powerprofiles.sh"

# --- Power Profiles ---
p_save="[SAVER]"
p_bal="[BALANCED]"
p_perf="[PERF]"
has_perf=0

if command -v powerprofilesctl >/dev/null 2>&1; then
    current=$(powerprofilesctl get 2>/dev/null)
    [ "$current" = "power-saver" ] && p_save="[*SAVER*]"
    [ "$current" = "balanced" ]    && p_bal="[*BALANCED*]"
    [ "$current" = "performance" ] && p_perf="[*PERF*]"
    powerprofilesctl list 2>/dev/null | grep -q "performance:" && has_perf=1
fi

# --- Battery Stats Header (Health & Wattage) ---
header="BATTERY"
if [ -n "$BAT" ]; then
    ef=$(cat "$BAT/energy_full" "$BAT/charge_full" 2>/dev/null | head -n 1 | tr -cd '0-9')
    ed=$(cat "$BAT/energy_full_design" "$BAT/charge_full_design" 2>/dev/null | head -n 1 | tr -cd '0-9')
    pw=$(tr -cd '0-9' < "$BAT/power_now" 2>/dev/null)

    health=""
    if [ -n "$ef" ] && [ -n "$ed" ] && [ "$ed" -gt 0 ]; then
        h_val=$((ef * 100 / ed))
        [ "$h_val" -gt 100 ] && h_val=100
        health="HLTH:${h_val}%"
    fi

    watts=""
    if [ -n "$pw" ] && [ "$pw" -gt 0 ]; then
        watts=$(awk -v p="$pw" 'BEGIN{printf "%.1fW", p/1000000}')
    else
        cur=$(tr -cd '0-9' < "$BAT/current_now" 2>/dev/null)
        volt=$(tr -cd '0-9' < "$BAT/voltage_now" 2>/dev/null)
        if [ -n "$cur" ] && [ -n "$volt" ] && [ "$cur" -gt 0 ] && [ "$volt" -gt 0 ]; then
            watts=$(awk -v c="$cur" -v v="$volt" 'BEGIN{printf "%.1fW", (c*v)/1000000000000}')
        fi
    fi

    header="BAT ${health} ${watts}"
fi

# --- Charge Threshold Section ---
limit_section=""
if [ -f "$THRESH_FILE" ]; then
    cur_lim=$(tr -cd '0-9' < "$THRESH_FILE" 2>/dev/null)
    l_80="[LIMIT 80%]"
    l_100="[LIMIT 100%]"
    [ "${cur_lim:-100}" -lt 100 ] && l_80="[*LIMIT 80%*]" || l_100="[*LIMIT 100%*]"

    limit_section="
^sep(CHARGE LIMIT)
$l_80,$BAT_SCRIPT set-limit 80
$l_100,$BAT_SCRIPT set-limit 100"
fi

# --- Show Time Toggle ---
[ -f "$TIME_STATE" ] && t_label="[*SHOW TIME*]" || t_label="[SHOW TIME]"

# --- Render jgmenu ---
{
    echo "^sep($header)"
    if command -v powerprofilesctl >/dev/null 2>&1; then
        echo "$p_save,$SELF set-profile power-saver"
        echo "$p_bal,$SELF set-profile balanced"
        [ "$has_perf" -eq 1 ] && echo "$p_perf,$SELF set-profile performance"
    fi
    [ -n "$limit_section" ] && printf "%s\n" "$limit_section"
    echo "^sep(DISPLAY)"
    echo "$t_label,$BAT_SCRIPT toggle-time"
} | jgmenu --simple

