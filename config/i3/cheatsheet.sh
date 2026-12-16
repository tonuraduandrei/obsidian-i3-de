#!/usr/bin/env bash

CONFIG="$HOME/.config/i3/config"

# Toggle off if already open
if pkill -f "rofi.*Keybinds"; then
    exit 0
fi

entries=$(awk '
function get_category(c,    s) {
    s = c
    sub(/^exec[[:space:]]+(--no-startup-id[[:space:]]+)?/, "", s)
    gsub(/^["\047]|["\047]$/, "", s)

    if (s ~ /btop|kitty|greenclip|nemo|Emote|rofi|cheatsheet|record_toggle|simplescreenrecorder|flameshot/) return "[Apps]"
    if (s ~ /playerctl|vol-up|vol-down|vol-mute/) return "[Media]"
    if (s ~ /workspace/) return "[Workspace]"
    if (s ~ /^(kill|fullscreen|floating|focus|move|split|layout)/) return "[Window]"
    return "[System]"
}

function humanize(c,    s) {
    s = c
    sub(/^exec[[:space:]]+(--no-startup-id[[:space:]]+)?/, "", s)
    gsub(/^["\047]|["\047]$/, "", s)

    # Apps & Launchers
    if (s ~ /btop/) return "System Monitor (btop)"
    if (s ~ /kitty/) return "Terminal"
    if (s ~ /greenclip/) return "Clipboard Manager (Greenclip)"
    if (s ~ /open_nemo\.sh|\bnemo\b/) return "File Manager (Nemo)"
    if (s ~ /Emote/) return "Emoji Picker"
    if (s ~ /rofi -show drun/) return "App Launcher"
    if (s ~ /cheatsheet\.sh/) return "Keybinds Cheatsheet"
    if (s ~ /record_toggle\.sh/) return "Toggle Screen Recording"
    if (s ~ /simplescreenrecorder/) return "Screen Recorder GUI (SimpleScreenRecorder)"
    if (s ~ /flameshot gui/) return "Screenshot Area (Flameshot GUI)"
    if (s ~ /flameshot full/) return "Screenshot Fullscreen (Saves in ~/Pictures)"
    if (s ~ /flameshot screen/) return "Screenshot Screen/Window (Copy to Clipboard)"

    # System & Hardware
    if (s ~ /mint-lock lock/) return "Lock Screen"
    if (s ~ /mint-lock-explorer/) return "Lock Screen Theme Explorer"
    if (s ~ /powermenu\.sh/) return "Power Menu"
    if (s ~ /osd\.sh bright-up/) return "Brightness Up"
    if (s ~ /osd\.sh bright-down/) return "Brightness Down"
    if (s ~ /touchpad_manual\.sh/) return "Toggle Touchpad"
    if (s == "reload") return "Reload i3 Configuration"
    if (s == "restart") return "Restart i3 In-Place"

    # Media & Volume
    if (s ~ /osd\.sh vol-up/) return "Volume Up"
    if (s ~ /osd\.sh vol-down/) return "Volume Down"
    if (s ~ /osd\.sh vol-mute/) return "Volume Mute / Unmute"
    if (s ~ /playerctl play-pause/) return "Play / Pause"
    if (s ~ /playerctl next/) return "Next Track"
    if (s ~ /playerctl previous/) return "Previous Track"

    # Window Management
    if (s == "kill") return "Close Focused Window"
    if (s ~ /^fullscreen toggle/) return "Toggle Fullscreen"
    if (s ~ /^floating toggle/) return "Toggle Floating Window"
    if (s ~ /^focus mode_toggle/) return "Switch Focus: Tiling / Floating"
    if (s ~ /^focus left/) return "Focus Window Left"
    if (s ~ /^focus right/) return "Focus Window Right"
    if (s ~ /^focus up/) return "Focus Window Up"
    if (s ~ /^focus down/) return "Focus Window Down"
    if (s ~ /^move left/) return "Move Window Left"
    if (s ~ /^move right/) return "Move Window Right"
    if (s ~ /^move up/) return "Move Window Up"
    if (s ~ /^move down/) return "Move Window Down"
    if (s ~ /^split h/) return "Split Horizontally"
    if (s ~ /^split v/) return "Split Vertically"
    if (s ~ /^layout stacking/) return "Layout: Stacking"
    if (s ~ /^layout tabbed/) return "Layout: Tabbed"
    if (s ~ /^layout toggle split/) return "Layout: Toggle Split"

    # Workspaces
    if (s ~ /^workspace number [0-9]+/) {
        sub(/^workspace number /, "", s)
        return "Switch to Workspace " s
    }
    if (s ~ /^move container to workspace number [0-9]+/) {
        sub(/^move container to workspace number /, "", s)
        return "Move Window to Workspace " s
    }

    return s
}

# Capture ## descriptions
/^[[:space:]]*##[[:space:]]+/ {
    desc = $0
    sub(/^[[:space:]]*##[[:space:]]+/, "", desc)
    next
}

# Match all bindsym lines
/^[[:space:]]*bindsym[[:space:]]+/ {
    line = $0
    sub(/^[[:space:]]*bindsym[[:space:]]+(--[a-zA-Z0-9-]+[[:space:]]+)*/, "", line)

    if (match(line, /[[:space:]]+/)) {
        key = substr(line, 1, RSTART - 1)
        cmd = substr(line, RSTART + RLENGTH)
    } else {
        next
    }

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
    gsub(/XF86AudioPlay/, "Play", key)
    gsub(/XF86AudioPause/, "Pause", key)
    gsub(/XF86AudioNext/, "Next Track", key)
    gsub(/XF86AudioPrev/, "Prev Track", key)
    gsub(/XF86MonBrightnessUp/, "Bright Up", key)
    gsub(/XF86MonBrightnessDown/, "Bright Down", key)
    gsub(/XF86TouchpadToggle/, "Touchpad Toggle", key)
    gsub(/XF86Tools/, "Tools Key", key)
    gsub(/XF86Favorites/, "Favorites Key", key)
    gsub(/\+/, " + ", key)

    cat = get_category(cmd)
    label = (desc != "") ? desc : humanize(cmd)

    # Pad using plain-text length, then wrap cat in Pango markup without regex sub()
    pad = sprintf("%*s", 13 - length(cat), "")
    styled_cat = "<span color=\"#C77DFF\" weight=\"bold\">" cat "</span>" pad

    printf "%s\t%s%-26s <span color=\"#7B5EA7\">-&gt;</span>  %s\t%s\n", cat, styled_cat, key, label, cmd
    desc = ""
    next
}

# Reset ## description on blank lines or regular # comments
/^[[:space:]]*$/ || /^[[:space:]]*#[^#]/ { desc = "" }
' "$CONFIG" | sort -s -t$'\t' -k1,1)

# Display formatted category + shortcut + description
selected=$(printf "%s\n" "$entries" | awk -F'\t' '{print $2}' | rofi -dmenu -i -markup-rows -p "Keybinds" \
    -mesg "<span color='#9D7BB8'>Filter: [Apps] [Media] [Window] [Workspace] [System]  |  Enter to run</span>" \
    -theme-str 'window { width: 840px; border: 2px; border-color: #9D4EDD; background-color: #080510E6; } mainbox { children: [inputbar, message, listview]; } textbox { text-color: #9D7BB8; } listview { lines: 16; }')

# Execute the selected command if user pressed Enter
if [ -n "$selected" ]; then
    cmd=$(printf "%s\n" "$entries" | awk -F'\t' -v sel="$selected" '$2 == sel {print $3; exit}')
    [ -n "$cmd" ] && i3-msg -q "$cmd"
fi

