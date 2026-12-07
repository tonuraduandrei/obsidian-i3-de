#!/usr/bin/env bash

WALL_DIR="$HOME/Pictures"
DEFAULT_WALL="$HOME/.config/i3/wallpaper.jpg"
CURRENT_LINK="$HOME/.config/i3/current_wallpaper"
THEME="$HOME/.config/rofi/wallpaper.rasi"
MIN_WIDTH=1000
MIN_HEIGHT=600

is_wallpaper_size() {
    local img="$1"
    local info dims w h

    info=$(file -b "$img" 2>/dev/null)
    dims=$(printf "%s" "$info" | grep -oE '[0-9]+[[:space:]]*x[[:space:]]*[0-9]+' | tail -n 1)

    if [ -n "$dims" ]; then
        w="${dims%%x*}"
        h="${dims##*x}"
        w="${w//[[:space:]]/}"
        h="${h//[[:space:]]/}"
        [ "$w" -ge "$MIN_WIDTH" ] && [ "$h" -ge "$MIN_HEIGHT" ]
        return $?
    fi

    [ "$(wc -c < "$img" 2>/dev/null || echo 0)" -gt 102400 ]
}

generate_list() {
    if [ -f "$DEFAULT_WALL" ]; then
        printf "[*] Default Eclipse\0icon\x1f%s\n" "$DEFAULT_WALL"
    fi

    if [ -d "$WALL_DIR" ]; then
        while IFS= read -r -d '' img; do
            if is_wallpaper_size "$img"; then
                name=$(basename "$img")
                printf "[~] %s\0icon\x1f%s\n" "$name" "$img"
            fi
        done < <(find "$WALL_DIR" -maxdepth 2 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -print0 | sort -z)
    fi
}

apply_wallpaper() {
    local target="$1"
    [ -z "$target" ] || [ ! -f "$target" ] && return 1

    # 1. Apply wallpaper and auto-update ~/.fehbg for reboot persistence
    feh --bg-fill "$target"

    # 2. Update symlink so lockscreens/themes can reference a single static path
    mkdir -p "$(dirname "$CURRENT_LINK")"
    ln -sf "$target" "$CURRENT_LINK"
}

CHOICE=$(generate_list | rofi -dmenu -i -p "[W] Wallpaper:" -show-icons -theme "$THEME")

[ -z "$CHOICE" ] && exit 0

if [[ "$CHOICE" == "[*] Default Eclipse" ]]; then
    apply_wallpaper "$DEFAULT_WALL"
else
    FILENAME="${CHOICE#\[~\] }"
    MATCH=$(find "$WALL_DIR" -maxdepth 2 -type f -name "$FILENAME" | head -n 1)
    [ -n "$MATCH" ] && apply_wallpaper "$MATCH"
fi


