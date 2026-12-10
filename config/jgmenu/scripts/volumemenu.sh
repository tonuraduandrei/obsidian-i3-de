#!/usr/bin/env bash

CUR_VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]+(?=%)' | head -n 1)
MUTE_STATE=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')

MENU=""

# 1. Mute / Unmute Option
if [ "$MUTE_STATE" = "yes" ]; then
    MENU+="[+] Unmute Audio,pactl set-sink-mute @DEFAULT_SINK@ 0 && pkill -RTMIN+10 i3blocks\n"
else
    MENU+="[X] Mute Audio,pactl set-sink-mute @DEFAULT_SINK@ 1 && pkill -RTMIN+10 i3blocks\n"
fi

# 2. Volume Levels Submenu
MENU+="[#] Volume Level,^checkout(volume)\n"

# 3. Pavucontrol Option
MENU+="[~] Audio Mixer (Pavucontrol),pavucontrol &\n"

# Submenu: 20-Segment Volume Levels (100% down to 0% in 5% steps)
MENU+="\n^tag(volume)\n"
for i in $(seq 20 -1 0); do
    PCT=$((i * 5))
    E=$((20 - i))
    BAR=$(printf "%${i}s" | tr " " "#")$(printf "%${E}s" | tr " " "-")
    
    if [ "$MUTE_STATE" = "no" ] && [ $(( (CUR_VOL + 2) / 5 * 5 )) -eq "$PCT" ]; then
        PREFIX="[>]"
    else
        PREFIX="[ ]"
    fi

    MENU+="${PREFIX} [${BAR}] ${PCT}%,pactl set-sink-mute @DEFAULT_SINK@ 0 && pactl set-sink-volume @DEFAULT_SINK@ ${PCT}% && pkill -RTMIN+10 i3blocks\n"
done

printf "%b" "$MENU" | jgmenu --simple

