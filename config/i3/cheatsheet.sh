#!/usr/bin/env bash

CONFIG="$HOME/.config/i3/config"

# Toggle off if already open
if pkill -f "rofi.*Keybinds"; then
    exit 0
fi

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
    if (space_idx == 0) next
    key = substr(line, 1, space_idx - 1)
    cmd = substr(line, space_idx + 1)

    # Format keys for readability
    gsub(/\$mod|Mod4/, "Super", key)
    gsub(/Mod1/, "Alt", key)
    gsub(/Control/, "Ctrl", key)
    gsub(/Shift\+slash/, "?", key)
    gsub(/Sys_Req/, "Print", key)
    gsub(/grave/, "`", key)
    gsub(/XF86AudioRaiseVolume/, "Vol Up", key)
    gsub(/XF86AudioLowerVolume/, "Vol Down", key)
    gsub(/XF86AudioMute/, "Vol Mute", key)
    gsub(/XF86AudioPlay|XF86AudioPause/, "Play/Pause", key)
    gsub(/XF86AudioNext/, "Next Track", key)
    gsub(/XF86AudioPrev/, "Prev Track", key)
    gsub(/XF86MonBrightnessUp/, "Bright Up", key)
    gsub(/XF86MonBrightnessDown/, "Bright Down", key)
    gsub(/XF86TouchpadToggle/, "Touchpad Toggle", key)
    gsub(/\+/, " + ", key)

    printf "%-26s ->  %s\t%s\n", key, desc, cmd
    next
}

# Reset description on blank lines or regular comments
/^[[:space:]]*$/ || /^[[:space:]]*#[^#]/ { desc = "" }
' "$CONFIG")

# Display only the formatted shortcut + description, keeping the command hidden after tab
selected=$(printf "%s\n" "$entries" | awk -F'\t' '{print $1}' | rofi -dmenu -i -p "Keybinds" \
    -mesg "Type to filter  |  Enter to run  |  Esc to close" \
    -theme-str 'window { width: 780px; border: 2px; border-color: #9D4EDD; background-color: #080510E6; } listview { lines: 16; }')

# Execute the selected command if user pressed Enter
if [ -n "$selected" ]; then
    cmd=$(printf "%s\n" "$entries" | awk -F'\t' -v sel="$selected" '$1 == sel {print $2; exit}')
    [ -n "$cmd" ] && i3-msg -q "$cmd"
fi

