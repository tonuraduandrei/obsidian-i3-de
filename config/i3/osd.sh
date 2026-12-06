#!/usr/bin/env bash
case "$1" in
    vol-up)
        CUR=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -n1)
        [ "${CUR:-0}" -lt 100 ] && pactl set-sink-volume @DEFAULT_SINK@ +5%
        VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -n1)
        dunstify -a "osd" -u low -r 9993 -h int:value:"$VOL" "Volume: ${VOL}%"
        pkill -RTMIN+10 i3blocks
        ;;
    vol-down)
        pactl set-sink-volume @DEFAULT_SINK@ -5%
        VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -n1)
        dunstify -a "osd" -u low -r 9993 -h int:value:"$VOL" "Volume: ${VOL}%"
        pkill -RTMIN+10 i3blocks
        ;;
    vol-mute)
        pactl set-sink-mute @DEFAULT_SINK@ toggle
        MUTE=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}')
        if [ "$MUTE" = "yes" ]; then
            dunstify -a "osd" -u low -r 9993 -h int:value:0 "Volume: Muted"
        else
            VOL=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\d+(?=%)' | head -n1)
            dunstify -a "osd" -u low -r 9993 -h int:value:"$VOL" "Volume: ${VOL}%"
        fi
        pkill -RTMIN+10 i3blocks
        ;;
    bright-up)
        command -v brightnessctl >/dev/null || exit 0
        brightnessctl set +5% >/dev/null
        BRI=$(brightnessctl -m | cut -d',' -f4 | tr -d '%')
        dunstify -a "osd" -u low -r 9994 -h int:value:"$BRI" "Brightness: ${BRI}%"
        ;;
    bright-down)
        command -v brightnessctl >/dev/null || exit 0
        brightnessctl set 5%- >/dev/null
        BRI=$(brightnessctl -m | cut -d',' -f4 | tr -d '%')
        dunstify -a "osd" -u low -r 9994 -h int:value:"$BRI" "Brightness: ${BRI}%"
        ;;
esac

