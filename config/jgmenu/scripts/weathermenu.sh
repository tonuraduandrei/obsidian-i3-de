#!/usr/bin/env bash

# Fetch active media info (if playerctl is installed & running)
MEDIA_BLOCK=""
if command -v playerctl >/dev/null 2>&1; then
    STATUS=$(playerctl status 2>/dev/null)
    if [[ "$STATUS" == "Playing" || "$STATUS" == "Paused" ]]; then
        TITLE=$(playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null | sed 's/^ - //; s/ - $//' | tr -d ',' | cut -c 1-30)
        [[ -z "$TITLE" ]] && TITLE="Active Media"
        [[ "$STATUS" == "Playing" ]] && P_BTN="[||] Pause" || P_BTN="[>]  Play"

        MEDIA_BLOCK=$(cat << EOF
^sep($TITLE)
$P_BTN,playerctl play-pause && pkill -RTMIN+10 i3blocks
[>>] Next Track,playerctl next && sleep 0.2 && pkill -RTMIN+10 i3blocks
[<<] Previous Track,playerctl previous && sleep 0.2 && pkill -RTMIN+10 i3blocks
^sep()
EOF
)
    fi
fi

# Fetch available audio output devices (sinks)
DEFAULT_SINK=$(pactl get-default-sink)
SINK_BLOCK=""
while IFS=$'\t' read -r NAME DESC; do
    [[ "$NAME" == "$DEFAULT_SINK" ]] && MARK="[*]" || MARK="[ ]"
    CLEAN_DESC=$(echo "$DESC" | sed -E 's/Analog Stereo|Digital Stereo \(HDMI\)|High Definition Audio Controller//g' | tr -d ',' | xargs | cut -c 1-28)
    SINK_BLOCK+="$MARK $CLEAN_DESC,pactl set-default-sink $NAME && pkill -RTMIN+10 i3blocks"$'\n'
done < <(pactl list sinks | awk '/Name:/{name=$2} /Description:/{$1=""; desc=$0; gsub(/^ /, "", desc); print name"\t"desc}')

# Render jgmenu matching your exact repo style
jgmenu --simple << EOF
${MEDIA_BLOCK}[+] Volume +10%,pactl set-sink-volume @DEFAULT_SINK@ +10% && pkill -RTMIN+10 i3blocks
[-] Volume -10%,pactl set-sink-volume @DEFAULT_SINK@ -10% && pkill -RTMIN+10 i3blocks
[M] Toggle Mute,pactl set-sink-mute @DEFAULT_SINK@ toggle && pkill -RTMIN+10 i3blocks
[!] Toggle Mic Mute,pactl set-source-mute @DEFAULT_SOURCE@ toggle && pkill -RTMIN+10 i3blocks
^sep()
${SINK_BLOCK}^sep()
[A] Open Audio Mixer (pavucontrol),pavucontrol
[T] Open Terminal Mixer (alsamixer),kitty --class 'floatingfloat' -e alsamixer
EOF

