#!/usr/bin/env bash

BT_STATE=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2; exit}')
MENU=""

if [ "$BT_STATE" = "yes" ]; then
    MENU+="[X] Disable Bluetooth,bluetoothctl power off && pkill -RTMIN+13 i3blocks\n"
    MENU+="[~] Scan for Devices (5s),bluetoothctl --timeout 5 scan on >/dev/null 2>&1 && $0\n"
else
    MENU+="[+] Enable Bluetooth,bluetoothctl power on && sleep 1 && pkill -RTMIN+13 i3blocks && $0\n"
fi

MENU+="^sep()\n"

if [ "$BT_STATE" = "yes" ]; then
    MENU+="^sep(Bluetooth Devices)\n"

    LIST_CONNECTED=""
    LIST_PAIRED=""
    LIST_NEW=""

    PAIRED_MACS=$(bluetoothctl devices Paired 2>/dev/null | awk '{print $2}')

    while IFS= read -r line; do
        MAC=$(echo "$line" | awk '{print $2}')
        NAME=$(echo "$line" | cut -d' ' -f3-)
        [ -z "$MAC" ] && continue
        # Skip raw MAC-only unnamed devices
        [[ "$NAME" =~ ^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$ ]] && continue

        INFO=$(bluetoothctl info "$MAC" 2>/dev/null)
        BAT=$(echo "$INFO" | awk -F'[()]' '/Battery Percentage:/ {print $2}')
        BAT_STR=""
        [ -n "$BAT" ] && BAT_STR=" (${BAT}%)"

        if echo "$INFO" | grep -q "Connected: yes"; then
            LIST_CONNECTED+="[>] ${NAME}${BAT_STR},bluetoothctl disconnect '$MAC' && pkill -RTMIN+13 i3blocks\n"
        elif printf "%s\n" "$PAIRED_MACS" | grep -Fxq "$MAC"; then
            LIST_PAIRED+="[*] $NAME,bluetoothctl connect '$MAC' && pkill -RTMIN+13 i3blocks\n"
        else
            LIST_NEW+="[ ] $NAME,bluetoothctl trust '$MAC' && bluetoothctl pair '$MAC' && bluetoothctl connect '$MAC' && pkill -RTMIN+13 i3blocks\n"
        fi
    done < <(bluetoothctl devices 2>/dev/null)

    MENU+="${LIST_CONNECTED}${LIST_PAIRED}${LIST_NEW}"
fi

MENU+="^sep()\n"
MENU+="[?] Legend,^checkout(legend)\n"

MENU+="\n^tag(legend)\n"
MENU+="[>] Connected (Disconnect),\n"
MENU+="[*] Paired (Connect),\n"
MENU+="[ ] Discovered (Pair),\n"
MENU+="[+] Enable Bluetooth,\n"
MENU+="[X] Disable Bluetooth,\n"
MENU+="[~] Scan devices (5s),\n"

printf "%b" "$MENU" | jgmenu --simple

