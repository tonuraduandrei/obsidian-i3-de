#!/usr/bin/env bash

SELF=$(realpath "$0" 2>/dev/null || echo "$0")
WIFI_STATE=$(nmcli -fields WIFI g 2>/dev/null | tail -n 1 | xargs)
WIRED_DEV=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null | awk -F: '$2=="ethernet" {print $1":"$3; exit}')

{
    if [ "$WIFI_STATE" = "enabled" ]; then
        echo "[X] Disable Wi-Fi,nmcli radio wifi off && pkill -RTMIN+12 i3blocks"
        echo "[~] Rescan Wi-Fi,notify-send -u low -t 2500 -i network-wireless 'Wi-Fi' 'Scanning for networks...' && nmcli device wifi rescan 2>/dev/null; sleep 2 && '$SELF'"
    else
        echo "[+] Enable Wi-Fi,nmcli radio wifi on && sleep 2 && pkill -RTMIN+12 i3blocks && '$SELF'"
    fi

    if [ -n "$WIRED_DEV" ]; then
        DEV_NAME="${WIRED_DEV%%:*}"
        DEV_STATE="${WIRED_DEV##*:}"
        if [ "$DEV_STATE" = "connected" ]; then
            echo "[X] Disconnect Wired ($DEV_NAME),nmcli device disconnect '$DEV_NAME' && pkill -RTMIN+12 i3blocks"
        else
            echo "[+] Connect Wired ($DEV_NAME),nmcli device connect '$DEV_NAME' && pkill -RTMIN+12 i3blocks"
        fi
    fi

    echo "^sep()"

    FORGET_ITEMS=""

    if [ "$WIFI_STATE" = "enabled" ]; then
        echo "^sep(Wi-Fi Networks)"
        ACTIVE_WIFI=$(nmcli -t -f ACTIVE,SSID device wifi 2>/dev/null | awk -F: '$1=="yes" {print $2; exit}')
        SAVED_CONNS=$(nmcli -g NAME,TYPE connection show 2>/dev/null | awk -F: '$2=="802-11-wireless" {print $1}')

        LIST_ACTIVE=""
        LIST_SAVED=""
        LIST_OTHER=""

        while IFS= read -r line; do
            # Split only on the FIRST unescaped colon (SECURITY:SSID)
            SEC="${line%%:*}"
            RAW_SSID="${line#*:}"
            # Unescape nmcli terse colons (\:)
            RAW_SSID="${RAW_SSID//\\:/:}"

            [ -z "$RAW_SSID" ] || [ "$RAW_SSID" = "--" ] && continue

            # Sanitize display label for jgmenu CSV/markup safety
            LABEL=$(printf "%s" "$RAW_SSID" | tr -d '],()<>^[\\')
            [ -z "$LABEL" ] && LABEL="Hidden Network"

            # Safely shell-escape the real SSID for commands
            ESC_SSID=$(printf "%q" "$RAW_SSID")

            IS_SAVED=0
            printf "%s\n" "$SAVED_CONNS" | grep -Fxq "$RAW_SSID" && IS_SAVED=1

            if [ "$RAW_SSID" = "$ACTIVE_WIFI" ]; then
                LIST_ACTIVE="${LIST_ACTIVE}[>] ${LABEL},nmcli connection down id ${ESC_SSID} && pkill -RTMIN+12 i3blocks"$'\n'
                FORGET_ITEMS="${FORGET_ITEMS}[-] ${LABEL},nmcli connection delete id ${ESC_SSID} && notify-send -u low -i network-wireless 'Wi-Fi' 'Forgot ${LABEL}' && pkill -RTMIN+12 i3blocks"$'\n'
            elif [ "$IS_SAVED" -eq 1 ]; then
                LIST_SAVED="${LIST_SAVED}[*] ${LABEL},notify-send -u low -i network-wireless 'Wi-Fi' 'Connecting to ${LABEL}...' && nmcli connection up id ${ESC_SSID} && pkill -RTMIN+12 i3blocks"$'\n'
                FORGET_ITEMS="${FORGET_ITEMS}[-] ${LABEL},nmcli connection delete id ${ESC_SSID} && notify-send -u low -i network-wireless 'Wi-Fi' 'Forgot ${LABEL}' && pkill -RTMIN+12 i3blocks"$'\n'
            elif [ "$SEC" = "--" ] || [ -z "$SEC" ]; then
                LIST_OTHER="${LIST_OTHER}[ ] ${LABEL},notify-send -u low -i network-wireless 'Wi-Fi' 'Connecting to ${LABEL}...' && nmcli device wifi connect ${ESC_SSID} && pkill -RTMIN+12 i3blocks"$'\n'
            else
                # Styled Rofi password prompt matching sudo.sh (with kitty fallback)
                CONN_CMD="bash -c 'SSID=${ESC_SSID}; sleep 0.15; if command -v rofi >/dev/null 2>&1; then PASS=\$(rofi -dmenu -password -p \" Wi-Fi\" -mesg \"Enter password for \$SSID\" -theme-str \"window {width: 420px;} listview {enabled: false;}\"); else PASS=\$(kitty --class floatingfloat -e bash -c \"read -s -p \\\"Password for \$SSID: \\\" p; printf %s \\\"\$p\\\"\"); fi; [ -z \"\$PASS\" ] && exit 0; notify-send -u low -i network-wireless \"Wi-Fi\" \"Connecting to \$SSID...\"; if nmcli device wifi connect \"\$SSID\" password \"\$PASS\"; then notify-send -u low -i network-wireless \"Wi-Fi\" \"Connected to \$SSID\"; pkill -RTMIN+12 i3blocks; else notify-send -u critical -i network-wireless \"Wi-Fi\" \"Failed to connect to \$SSID\"; nmcli connection delete id \"\$SSID\" >/dev/null 2>&1; fi'"
                LIST_OTHER="${LIST_OTHER}[#] ${LABEL},${CONN_CMD}"$'\n'
            fi
        done < <(nmcli -t -f SECURITY,SSID device wifi list 2>/dev/null | awk -F: '!seen[$2]++')

        ALL_NETS="${LIST_ACTIVE}${LIST_SAVED}${LIST_OTHER}"
        if [ -n "$ALL_NETS" ]; then
            printf "%s" "$ALL_NETS"
        else
            echo "(No networks found),"
        fi
    fi

    echo "^sep()"
    [ -n "$FORGET_ITEMS" ] && echo "[-] Forget Network,^checkout(forget)"
    echo "[?] Legend,^checkout(legend)"

    if [ -n "$FORGET_ITEMS" ]; then
        echo "^tag(forget)"
        echo "^sep(Forget Saved Wi-Fi)"
        printf "%s" "$FORGET_ITEMS"
    fi

    echo "^tag(legend)"
    echo "[>] Connected Wi-Fi (Disconnect),"
    echo "[*] Saved Wi-Fi (Connect),"
    echo "[ ] Open Wi-Fi network,"
    echo "[#] Password-protected network,"
    echo "[+] Enable / Connect,"
    echo "[X] Disable / Disconnect,"
    echo "[~] Rescan networks,"
    echo "[-] Forget Network,"
} | jgmenu --simple

