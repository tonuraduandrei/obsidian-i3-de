#!/usr/bin/env bash

{
    # 1. Media Player Detection & Controls (MPRIS)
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
            SHORT_TITLE=$(playerctl -p "$PLAYER" metadata --format "{{artist}} - {{title}}" 2>/dev/null \
                | sed 's/^ - //; s/ - $//' \
                | tr -d ',()<>^' \
                | cut -c 1-30)

            [ -z "$SHORT_TITLE" ] && SHORT_TITLE="$PLAYER"
            [ "$STATUS" = "Playing" ] && P_BTN="[||] Pause" || P_BTN="[>] Play"

            echo "^sep(NOW PLAYING)"
            echo "♪ $SHORT_TITLE,bash -c 'T=\$(playerctl -p \"$PLAYER\" metadata title 2>/dev/null); A=\$(playerctl -p \"$PLAYER\" metadata artist 2>/dev/null); AL=\$(playerctl -p \"$PLAYER\" metadata album 2>/dev/null); ART=\$(playerctl -p \"$PLAYER\" metadata mpris:artUrl 2>/dev/null); ICON=\"audio-x-generic\"; if [[ \"\$ART\" == file://* ]]; then F=\"\${ART#file://}\"; [ -f \"\$F\" ] && ICON=\"\$F\"; elif [[ \"\$ART\" == http* ]]; then curl -sL --max-time 2 \"\$ART\" -o /tmp/obsidian-cover.jpg && [ -s /tmp/obsidian-cover.jpg ] && ICON=\"/tmp/obsidian-cover.jpg\"; fi; MSG=\"\"; [ -n \"\$T\" ] && MSG=\"\$T\"; [ -n \"\$A\" ] && MSG=\"\${MSG:+\$MSG\n}Artist: \$A\"; [ -n \"\$AL\" ] && MSG=\"\${MSG:+\$MSG\n}Album: \$AL\"; [ -n \"\$MSG\" ] && notify-send -u low -i \"\$ICON\" \"Now Playing [$PLAYER]\" \"\$MSG\"'"
            echo "$P_BTN,playerctl -p '$PLAYER' play-pause && pkill -RTMIN+10 i3blocks"
            echo "[N] Next Track,playerctl -p '$PLAYER' next && sleep 0.2 && pkill -RTMIN+10 i3blocks"
            echo "[P] Previous Track,playerctl -p '$PLAYER' previous && sleep 0.2 && pkill -RTMIN+10 i3blocks"
            echo "^sep()"
        fi
    fi

    # 2. Smart Microphone Selection (Fixes headset vs. internal mic mismatch)
    ACTIVE_MIC=$(pactl list short sources 2>/dev/null | grep -v "\.monitor" | awk '/RUNNING/ {print $2; exit}')
    if [ -z "$ACTIVE_MIC" ]; then
        ACTIVE_MIC=$(pactl list short sources 2>/dev/null | grep -v "\.monitor" | grep -iE "headset|headphone|usb|bluez" | awk '{print $2; exit}')
    fi
    [ -z "$ACTIVE_MIC" ] && ACTIVE_MIC="@DEFAULT_SOURCE@"

    # 3. Live Mute Status Labels
    SINK_MUTED=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | awk '{print $2}')
    MIC_MUTED=$(pactl get-source-mute "$ACTIVE_MIC" 2>/dev/null | awk '{print $2}')

    [ "$SINK_MUTED" = "yes" ] && SINK_LABEL="[M] Unmute Speakers (MUTED)" || SINK_LABEL="[M] Mute Speakers"
    [ "$MIC_MUTED" = "yes" ] && MIC_LABEL="[!] Unmute Mic (MUTED)" || MIC_LABEL="[!] Mute Mic"

    # 4. System Audio Controls
    echo "$SINK_LABEL,pactl set-sink-mute @DEFAULT_SINK@ toggle && pkill -RTMIN+10 i3blocks"
    echo "$MIC_LABEL,pactl set-source-mute '$ACTIVE_MIC' toggle && pkill -RTMIN+10 i3blocks"
    echo "^sep()"
    echo "[A] Open Audio Settings (pavucontrol),pavucontrol"
} | jgmenu --simple

