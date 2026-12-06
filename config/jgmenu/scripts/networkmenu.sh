#!/usr/bin/env bash

WIFI_STATE=$(nmcli -fields WIFI g | tail -n 1 | xargs)
WIRED_DEV=$(nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2 ~ "ethernet" {print $1":"$3; exit}')

MENU=""
if [[ "$WIFI_STATE" == "enabled" ]]; then
    MENU+="[Disable Wi-Fi],nmcli radio wifi off && pkill -RTMIN+12 i3blocks\n"
    MENU+="[Rescan Wi-Fi],nmcli device wifi rescan && sleep 2 && $0\n"
else
    MENU+="[Enable Wi-Fi],nmcli radio wifi on && sleep 2 && $0\n"
fi

if [[ -n "$WIRED_DEV" ]]; then
    DEV_NAME="${WIRED_DEV%%:*}"
    DEV_STATE="${WIRED_DEV##*:}"
    if [[ "$DEV_STATE" == "connected" ]]; then
        MENU+="[Disconnect Wired ($DEV_NAME)],nmcli device disconnect \"$DEV_NAME\" && pkill -RTMIN+12 i3blocks\n"
    else
        MENU+="[Connect Wired ($DEV_NAME)],nmcli device connect \"$DEV_NAME\" && pkill -RTMIN+12 i3blocks\n"
    fi
fi

MENU+="[Advanced Connection Editor],nm-connection-editor\n"

if [[ "$WIFI_STATE" == "enabled" ]]; then
    MENU+="^sep()\n"
    while IFS=: read -r SEC SSID; do
        [[ -z "$SSID" ]] && continue
        TAG=$([[ -z "$SEC" ]] && echo "OPEN" || echo "LOCK")
        if nmcli -g NAME connection show | grep -Fxq "$SSID"; then
            MENU+="[$TAG] $SSID,nmcli connection up id \"$SSID\" && pkill -RTMIN+12 i3blocks\n"
        elif [[ "$TAG" == "OPEN" ]]; then
            MENU+="[$TAG] $SSID,nmcli device wifi connect \"$SSID\" && pkill -RTMIN+12 i3blocks\n"
        else
            MENU+="[$TAG] $SSID,kitty --class \"LinecastFloat\" -e bash -c 'read -s -p \"Password for $SSID: \" p; echo; nmcli device wifi connect \"$SSID\" password \"\$p\" && pkill -RTMIN+12 i3blocks'\n"
        fi
    done < <(nmcli -t -f SECURITY,SSID device wifi list | awk -F: '!seen[$2]++')
fi

printf "%b" "$MENU" | jgmenu --simple

