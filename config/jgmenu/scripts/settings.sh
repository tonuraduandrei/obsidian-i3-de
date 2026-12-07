#!/usr/bin/env bash

# Only open jgmenu on left-click (BLOCK_BUTTON == 1) or when passed --open from a keybind
if [ "$BLOCK_BUTTON" != "1" ] && [ "$1" != "--open" ]; then
    echo "[⚙]"
    exit 0
fi

jgmenu --simple <<EOF
[A] Appearance and Themes,lxappearance
[D] Display and Monitors,arandr
[V] Audio Mixer,pavucontrol
[N] Network and VPN,nm-connection-editor
[L] Lockscreen Themes,gtk-launch mint-lock-explorer
^sep()
[W] Wallpapers,~/.config/rofi/scripts/wallpaper.sh
[R] Reload i3 Config,i3-msg reload
EOF

echo "[⚙]"

