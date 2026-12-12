#!/usr/bin/env bash

# Right-click opens Bar Modules directly
if [ "$BLOCK_BUTTON" = "3" ]; then
    setsid -f ~/.config/jgmenu/scripts/barblocks.sh >/dev/null 2>&1
    echo "[⚙]"
    exit 0
fi

# Only open jgmenu on left-click (BLOCK_BUTTON == 1) or when passed --open from a keybind
if [ "$BLOCK_BUTTON" != "1" ] && [ "$1" != "--open" ]; then
    echo "[⚙]"
    exit 0
fi

{
cat <<'JGEOF'
[H] Welcome and Help,setsid -f ~/.config/i3/welcome.py --force
^sep()
[A] Appearance and Themes,lxappearance
[D] Display and Monitors,arandr
[N] Network and VPN,nm-connection-editor
[L] Lockscreen Themes,gtk-launch mint-lock-explorer
^sep()
[M] Maintenance,^checkout(maintenance)
[B] Change Menu,^pipe(~/.config/jgmenu/scripts/barblocks.sh)
[W] Wallpapers,setsid -f ~/.config/rofi/scripts/wallpaper.sh
[R] Reload i3 Config,i3-msg reload
JGEOF
~/.config/jgmenu/scripts/system-maintenance.sh
} | jgmenu --simple

echo "[⚙]"
