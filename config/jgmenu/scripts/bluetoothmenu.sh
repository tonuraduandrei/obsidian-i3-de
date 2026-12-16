#!/usr/bin/env bash

BT_STATE=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2; exit}')
SELF=$(realpath "$0" 2>/dev/null || echo "$0")
MAC_RE='^([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}$'

{
    if [ "$BT_STATE" = "yes" ]; then
        echo "[X] Disable Bluetooth,bluetoothctl power off && pkill -RTMIN+13 i3blocks"
        echo "[~] Scan for Devices (5s),notify-send -u low -t 5000 -i bluetooth 'Bluetooth' 'Scanning for devices (5s)...' && bluetoothctl --timeout 5 scan on >/dev/null 2>&1 && '$SELF'"
    else
        echo "[+] Enable Bluetooth,bluetoothctl power on && sleep 1 && pkill -RTMIN+13 i3blocks && '$SELF'"
    fi

    echo "^sep()"

    FORGET_ITEMS=""

    if [ "$BT_STATE" = "yes" ]; then
        echo "^sep(Bluetooth Devices)"

        LIST_CONNECTED=""
        LIST_PAIRED=""
        LIST_NEW=""

        PAIRED_MACS=$(bluetoothctl devices Paired 2>/dev/null | awk '{print $2}')
        [ -z "$PAIRED_MACS" ] && PAIRED_MACS=$(bluetoothctl paired-devices 2>/dev/null | awk '{print $2}')

        while IFS= read -r line; do
            MAC=$(echo "$line" | awk '{print $2}')
            RAW_NAME=$(echo "$line" | cut -d' ' -f3-)
            [ -z "$MAC" ] && continue

            # Skip raw MAC-only unnamed devices
            [[ "$RAW_NAME" =~ $MAC_RE ]] && continue

            # Strip characters that break jgmenu CSV/markup syntax
            NAME=$(printf "%s" "$RAW_NAME" | tr -d '],()<>^[\\')
            [ -z "$NAME" ] && NAME="$MAC"

            INFO=$(bluetoothctl info "$MAC" 2>/dev/null)
            BAT=$(echo "$INFO" | awk -F'[()]' '/Battery Percentage:/ {print $2}')
            BAT_STR=""
            [ -n "$BAT" ] && BAT_STR=" (${BAT}%)"

            IS_PAIRED=0
            printf "%s\n" "$PAIRED_MACS" | grep -Fxq "$MAC" && IS_PAIRED=1

            if echo "$INFO" | grep -q "Connected: yes"; then
                LIST_CONNECTED="${LIST_CONNECTED}[>] ${NAME}${BAT_STR},bluetoothctl disconnect '$MAC' && pkill -RTMIN+13 i3blocks"$'\n'
                FORGET_ITEMS="${FORGET_ITEMS}[-] ${NAME},bluetoothctl remove '$MAC' && notify-send -u low -i bluetooth 'Bluetooth' 'Unpaired ${NAME}' && pkill -RTMIN+13 i3blocks"$'\n'
            elif [ "$IS_PAIRED" -eq 1 ]; then
                LIST_PAIRED="${LIST_PAIRED}[*] ${NAME},bluetoothctl connect '$MAC' && pkill -RTMIN+13 i3blocks"$'\n'
                FORGET_ITEMS="${FORGET_ITEMS}[-] ${NAME},bluetoothctl remove '$MAC' && notify-send -u low -i bluetooth 'Bluetooth' 'Unpaired ${NAME}' && pkill -RTMIN+13 i3blocks"$'\n'
            else
                LIST_NEW="${LIST_NEW}[ ] ${NAME},bluetoothctl trust '$MAC' && bluetoothctl pair '$MAC' && bluetoothctl connect '$MAC' && pkill -RTMIN+13 i3blocks"$'\n'
            fi
        done < <(bluetoothctl devices 2>/dev/null)

        ALL_DEVICES="${LIST_CONNECTED}${LIST_PAIRED}${LIST_NEW}"
        if [ -n "$ALL_DEVICES" ]; then
            printf "%s" "$ALL_DEVICES"
        else
            echo "(No devices found),"
        fi
    fi

    echo "^sep()"
    [ -n "$FORGET_ITEMS" ] && echo "[-] Forget Device,^checkout(forget)"
    echo "[?] Legend,^checkout(legend)"

    if [ -n "$FORGET_ITEMS" ]; then
        echo "^tag(forget)"
        echo "^sep(Unpair Device)"
        printf "%s" "$FORGET_ITEMS"
    fi

    echo "^tag(legend)"
    echo "[>] Connected (Disconnect),"
    echo "[*] Paired (Connect),"
    echo "[ ] Discovered (Pair),"
    echo "[+] Enable Bluetooth,"
    echo "[X] Disable Bluetooth,"
    echo "[~] Scan devices (5s),"
    echo "[-] Forget Device (Unpair),"
} | jgmenu --simple

