#!/usr/bin/env bash

# Always print the block label immediately so i3blocks never stalls or sees jgmenu's exit 1
echo "[⚙]"

# Right-click opens Bar Modules directly
if [ "$BLOCK_BUTTON" = "3" ]; then
    setsid -f ~/.config/jgmenu/scripts/barblocks.sh >/dev/null 2>&1
    exit 0
fi

# Only open jgmenu on left-click (BLOCK_BUTTON == 1) or when passed --open from a keybind
if [ "$BLOCK_BUTTON" != "1" ] && [ "$1" != "--open" ]; then
    exit 0
fi

setsid -f bash -c '
if [ -f /tmp/obsidian-nightlight ]; then
    NL_LABEL="[O] Night Light: ON (3800K)"
else
    NL_LABEL="[O] Night Light: OFF"
fi

{
cat << "JGEOF"
[H] Welcome and Help,setsid -f ~/.config/i3/welcome.py --force
^sep()
[A] Appearance and Themes,lxappearance
[D] Display and Monitors,arandr
JGEOF
echo "${NL_LABEL},~/.config/i3/nightlight.sh"
cat << "JGEOF"
[N] Network and VPN,nm-connection-editor
[L] Lockscreen Themes,gtk-launch mint-lock-explorer
^sep()
[M] Maintenance,^checkout(maintenance)
[B] Change Menu,^pipe(~/.config/jgmenu/scripts/barblocks.sh)
[W] Wallpapers,setsid -f ~/.config/rofi/scripts/wallpaper.sh
[R] Reload i3 Config,i3-msg reload && notify-send -u low -i system-run "i3wm" "Configuration reloaded"
JGEOF
~/.config/jgmenu/scripts/system-maintenance.sh
} | jgmenu --simple
' >/dev/null 2>&1

