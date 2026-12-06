#!/usr/bin/env bash
echo '{"version":1,"click_events":true}'
echo '['
echo '[],'

# Status loop in background
(
    while true; do
        BAT=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -n1)
        TIME=$(date +'%H:%M:%S')
        REC_JSON=""
        if [ -f /tmp/i3_ffmpeg_rec.pid ] && kill -0 "$(cat /tmp/i3_ffmpeg_rec.pid)" 2>/dev/null; then
            REC_JSON='{"name":"rec","full_text":"● REC  |  ","color":"#ff5555","separator":false},'
        fi
        echo "[${REC_JSON}{\"name\":\"bat\",\"full_text\":\"BAT: ${BAT:-AC}%  |  \",\"color\":\"#bd93f9\",\"separator\":false},{\"name\":\"clock\",\"full_text\":\"${TIME} \",\"color\":\"#ffffff\"}],"
        sleep 1
    done
) &

# Click listener in foreground (reads i3bar click events directly from stdin)
while IFS= read -r line; do
    if [[ "$line" == *'"name":"clock"'* ]]; then
        DISPLAY=:0 gsimplecal >/dev/null 2>&1 &
    elif [[ "$line" == *'"name":"rec"'* ]]; then
        DISPLAY=:0 ~/.config/i3/record_toggle.sh >/dev/null 2>&1 &
    fi
done
