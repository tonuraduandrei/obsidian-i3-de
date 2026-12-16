#!/usr/bin/env sh

BAT=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
THRESH_FILE="$BAT/charge_control_end_threshold"
BAT_SCRIPT="$HOME/.config/jgmenu/scripts/battery.sh"

# --- Power Profiles ---
p_save="[SAVER]"
p_bal="[BALANCED]"
p_perf="[PERF]"

if command -v powerprofilesctl >/dev/null 2>&1; then
    current=$(powerprofilesctl get 2>/dev/null)
    [ "$current" = "power-saver" ] && p_save="[*SAVER*]"
    [ "$current" = "balanced" ]    && p_bal="[*BALANCED*]"
    [ "$current" = "performance" ] && p_perf="[*PERF*]"
fi

# --- Battery Stats Header (Health & Wattage) ---
header="BATTERY"
if [ -n "$BAT" ]; then
    ef=$(cat "$BAT/energy_full" "$BAT/charge_full" 2>/dev/null | head -n 1)
    ed=$(cat "$BAT/energy_full_design" "$BAT/charge_full_design" 2>/dev/null | head -n 1)
    pw=$(cat "$BAT/power_now" 2>/dev/null)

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
        cur=$(cat "$BAT/current_now" 2>/dev/null)
        volt=$(cat "$BAT/voltage_now" 2>/dev/null)
        if [ -n "$cur" ] && [ -n "$volt" ] && [ "$cur" -gt 0 ] && [ "$volt" -gt 0 ]; then
            watts=$(awk -v c="$cur" -v v="$volt" 'BEGIN{printf "%.1fW", (c*v)/1000000000000}')
        fi
    fi

    header="BAT ${health} ${watts}"
fi

# --- Charge Threshold Section ---
limit_section=""
if [ -f "$THRESH_FILE" ]; then
    cur_lim=$(cat "$THRESH_FILE" 2>/dev/null)
    l_80="[LIMIT 80%]"
    l_100="[LIMIT 100%]"
    [ "${cur_lim:-100}" -lt 100 ] && l_80="[*LIMIT 80%*]" || l_100="[*LIMIT 100%*]"

    cmd_80="sh -c 'echo 80 > $THRESH_FILE; pkill -RTMIN+10 i3blocks'"
    cmd_100="sh -c 'echo 100 > $THRESH_FILE; pkill -RTMIN+10 i3blocks'"

    limit_section="
^sep(CHARGE LIMIT)
$l_80,$cmd_80
$l_100,$cmd_100"
fi

# --- Show Time Toggle (flips SHOW_TIME= directly inside battery.sh) ---
show_tm=$(grep -m1 '^SHOW_TIME=' "$BAT_SCRIPT" 2>/dev/null | cut -d= -f2)
[ "$show_tm" = "1" ] && t_label="[*SHOW TIME*]" || t_label="[SHOW TIME]"
cmd_time="sh -c 'grep -q \"^SHOW_TIME=1\" \"$BAT_SCRIPT\" && sed -i \"s/^SHOW_TIME=1/SHOW_TIME=0/\" \"$BAT_SCRIPT\" || sed -i \"s/^SHOW_TIME=0/SHOW_TIME=1/\" \"$BAT_SCRIPT\"; pkill -RTMIN+10 i3blocks'"

# --- Render jgmenu ---
{
    echo "^sep($header)"
    if command -v powerprofilesctl >/dev/null 2>&1; then
        echo "$p_save,sh -c 'powerprofilesctl set power-saver; pkill -RTMIN+10 i3blocks'"
        echo "$p_bal,sh -c 'powerprofilesctl set balanced; pkill -RTMIN+10 i3blocks'"
        echo "$p_perf,sh -c 'powerprofilesctl set performance; pkill -RTMIN+10 i3blocks'"
    fi
    [ -n "$limit_section" ] && printf "%s\n" "$limit_section"
    echo "^sep(DISPLAY)"
    echo "$t_label,$cmd_time"
} | jgmenu --simple

