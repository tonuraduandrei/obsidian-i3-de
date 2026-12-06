#!/usr/bin/env bash

WIFI_STATE=$(nmcli -fields WIFI g | tail -n 1 | xargs)
WIRED_DEV=$(nmcli -t -f DEVICE,TYPE,STATE device | awk -F: '$2=="ethernet" {print $1":"$3; exit}')

if [ "$WIFI_STATE" = "enabled" ]; then
    MENU+="[X] Disable Wi-Fi,nmcli radio wifi off && pkill -RTMIN+12 i3blocks\n"
    MENU+="[~] Rescan Wi-Fi,nmcli device wifi rescan && sleep 2 && $0\n"
else
    MENU+="[+] Enable Wi-Fi,nmcli radio wifi on && sleep 2 && $0\n"
fi

if [ -n "$WIRED_DEV" ]; then
    DEV_NAME="${WIRED_DEV%%:*}"
    DEV_STATE="${WIRED_DEV##*:}"
    if [ "$DEV_STATE" = "connected" ]; then
        MENU+="[X] Disconnect Wired ($DEV_NAME),nmcli device disconnect '$DEV_NAME' && pkill -RTMIN+12 i3blocks\n"
    else
        MENU+="[+] Connect Wired ($DEV_NAME),nmcli device connect '$DEV_NAME' && pkill -RTMIN+12 i3blocks\n"
    fi
fi

MENU+="^sep()\n"

if [ "$WIFI_STATE" = "enabled" ]; then
    MENU+="^sep(Wi-Fi Networks)\n"
    ACTIVE_WIFI=$(nmcli -t -f ACTIVE,SSID device wifi | awk -F: '$1=="yes" {print $2; exit}')
    SAVED_CONNS=$(nmcli -g NAME connection show)

    LIST_ACTIVE=""
    LIST_SAVED=""
    LIST_OTHER=""

    while IFS=: read -r SEC SSID; do
        [ -z "$SSID" ] && continue
        [ "$SSID" = "--" ] && continue
        if [ "$SSID" = "$ACTIVE_WIFI" ]; then
            LIST_ACTIVE+="[>] $SSID,nmcli connection down id '$SSID' && pkill -RTMIN+12 i3blocks\n"
        elif printf "%s\n" "$SAVED_CONNS" | grep -Fxq "$SSID"; then
            LIST_SAVED+="[*] $SSID,nmcli connection up id '$SSID' && pkill -RTMIN+12 i3blocks\n"
        elif [ "$SEC" = "--" ] || [ -z "$SEC" ]; then
            LIST_OTHER+="[ ] $SSID,nmcli device wifi connect '$SSID' && pkill -RTMIN+12 i3blocks\n"
        else
            LIST_OTHER+="[#] $SSID,kitty --class 'floatingfloat' -e bash -c 'read -s -p \"Password for $SSID: \" pass; echo; nmcli device wifi connect \"$SSID\" password \"$pass\" && pkill -RTMIN+12 i3blocks'\n"
        fi
    done < <(nmcli -t -f SECURITY,SSID device wifi list | awk -F: '!seen[$2]++')

    MENU+="${LIST_ACTIVE}${LIST_SAVED}${LIST_OTHER}"
fi

MENU+="^sep()\n"
MENU+="[?] Legend,^checkout(legend)\n"

MENU+="\n^tag(legend)\n"
MENU+="[>] Connected Wi-Fi (Click to disconnect),\n"
MENU+="[*] Saved Wi-Fi network,\n"
MENU+="[ ] Open Wi-Fi network,\n"
MENU+="[#] Password-protected network,\n"
MENU+="[+] Enable / Connect,\n"
MENU+="[X] Disable / Disconnect,\n"
MENU+="[~] Rescan networks,\n"

printf "%b" "$MENU" | jgmenu --simple

