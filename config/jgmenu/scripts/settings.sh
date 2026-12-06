#!/usr/bin/env bash

# Only open the jgmenu popup on left-click (BLOCK_BUTTON == 1) or direct keybind launch
if [ -n "$BLOCK_BUTTON" ] && [ "$BLOCK_BUTTON" != "1" ]; then
    echo "[⚙]"
    exit 0
fi

# Build dynamic jgmenu submenu entries from ~/Pictures
WALL_ENTRIES=""
if [ -d "$HOME/Pictures" ]; then
    while IFS= read -r -d '' img; do
        name=$(basename "$img")
        WALL_ENTRIES+="[~] $name,feh --bg-fill \"$img\"\n"
    done < <(find "$HOME/Pictures" -maxdepth 2 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0 | sort -z)
fi

if [ -z "$WALL_ENTRIES" ]; then
    WALL_ENTRIES="[!] No images in ~/Pictures,\n"
fi

# Pipe main menu + wallpaper submenu directly into jgmenu
printf "%b" "\
[A] Appearance and Themes,lxappearance
[D] Display and Monitors,arandr
[V] Audio Mixer,pavucontrol
[N] Network and VPN,nm-connection-editor
[L] Lockscreen Themes,gtk-launch mint-lock-explorer
^sep()
[W] Wallpapers,^checkout(wallpapers)
[R] Reload i3 Config,i3-msg reload

^tag(wallpapers)
[*] Default Eclipse,feh --bg-fill ~/.config/i3/wallpaper.jpg
^sep()
${WALL_ENTRIES}" | jgmenu --simple

echo "[⚙]"

