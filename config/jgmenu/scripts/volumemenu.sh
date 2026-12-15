#!/usr/bin/env bash

{
    if command -v playerctl >/dev/null 2>&1; then
        PLAYER=""
        for p in $(playerctl -l 2>/dev/null); do
            if [ "$(playerctl -p "$p" status 2>/dev/null)" = "Playing" ]; then
                PLAYER="$p"
                break
            fi
        done
        if [ -z "$PLAYER" ]; then
            for p in $(playerctl -l 2>/dev/null); do
                if [ "$(playerctl -p "$p" status 2>/dev/null)" = "Paused" ]; then
                    PLAYER="$p"
                    break
                fi
            done
        fi

        if [ -n "$PLAYER" ]; then
            STATUS=$(playerctl -p "$PLAYER" status 2>/dev/null)
            SHORT_TITLE=$(playerctl -p "$PLAYER" metadata --format '{{artist}} - {{title}}' 2>/dev/null \
                | sed 's/^ - //; s/ - $//' \
                | tr -d ',()<>^' \
                | cut -c 1-30)
            [ -z "$SHORT_TITLE" ] && SHORT_TITLE="$PLAYER"
            [ "$STATUS" = "Playing" ] && P_BTN="[||] Pause" || P_BTN="[>]  Play"

            echo "^sep(NOW PLAYING)"
            echo "♪ $SHORT_TITLE,notify-send -u low -i audio-x-generic 'Now Playing [$PLAYER]' \"\$(playerctl -p '$PLAYER' metadata --format '{{title}}\nArtist: {{artist}}\nAlbum: {{album}}')\""
            echo "$P_BTN,playerctl -p '$PLAYER' play-pause && pkill -RTMIN+10 i3blocks"
            echo "[N]  Next Track,playerctl -p '$PLAYER' next && sleep 0.2 && pkill -RTMIN+10 i3blocks"
            echo "[P]  Previous Track,playerctl -p '$PLAYER' previous && sleep 0.2 && pkill -RTMIN+10 i3blocks"
            echo "^sep()"
        fi
    fi

    echo "[M] Toggle Mute,pactl set-sink-mute @DEFAULT_SINK@ toggle && pkill -RTMIN+10 i3blocks"
    echo "[!] Toggle Mic Mute,pactl set-source-mute @DEFAULT_SOURCE@ toggle && pkill -RTMIN+10 i3blocks"
    echo "^sep()"
    echo "[A] Open Audio Settings (pavucontrol),pavucontrol"
} | jgmenu --simple

