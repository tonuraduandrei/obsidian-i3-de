#!/usr/bin/env bash

CONFIG="$HOME/.config/i3/config"

entries=$(awk '
/^[[:space:]]*##[[:space:]]+/ {
    desc = $0
    sub(/^[[:space:]]*##[[:space:]]+/, "", desc)
    next
}

/^[[:space:]]*bindsym[[:space:]]+/ && desc != "" {
    line = $0
    sub(/^[[:space:]]*bindsym[[:space:]]+(--release[[:space:]]+)?/, "", line)

    space_idx = index(line, " ")
    if (space_idx == 0) { desc = ""; next }
    key = substr(line, 1, space_idx - 1)

    # Format keys for readability
    gsub(/\$mod|Mod4/, "Super", key)
    gsub(/Mod1/, "Alt", key)
    gsub(/Control/, "Ctrl", key)
    gsub(/Shift\+slash/, "?", key)
    gsub(/Sys_Req/, "Print", key)
    gsub(/grave/, "`", key)
    gsub(/\+/, " + ", key)

    printf "%-26s ->  %s\n", key, desc
    desc = ""
    next
}

# Reset description if a non-bindsym, non-empty line appears
!/^[[:space:]]*$/ { desc = "" }
' "$CONFIG")

# Toggle off if already open
if pkill -f "rofi.*Keybinds"; then
    exit 0
fi

printf "%s\n" "$entries" | rofi -dmenu -i -p "Keybinds" \
    -mesg "Type to filter  |  Esc to close" \
    -theme-str 'window { width: 780px; border: 2px; border-color: #9D4EDD; background-color: #080510E6; } listview { lines: 16; }'


