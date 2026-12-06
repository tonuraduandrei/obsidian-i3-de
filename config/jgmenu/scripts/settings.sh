#!/usr/bin/env bash

# Print the i3blocks bar label first
echo "⚙"

# Only open the jgmenu popup on left-click ($BLOCK_BUTTON == 1)
if [ "$BLOCK_BUTTON" != "1" ]; then
    exit 0
fi

# Build dynamic wallpaper submenu entries from ~/Pictures
wallpapers=""
shopt -s nullglob nocaseglob
for img in "$HOME/Pictures/"*.{jpg,jpeg,png}; do
    name=$(basename "$img")
    wallpapers+="${name},feh --bg-fill '${img}',preferences-desktop-wallpaper\n"
done
shopt -u nullglob nocaseglob

if [ -z "$wallpapers" ]; then
    wallpapers="No images in ~/Pictures,true,dialog-information\n"
fi

# Pipe CSV menu into jgmenu anchored at the cursor
printf "%b" "\
Appearance and Themes,lxappearance,preferences-desktop-theme
Display and Monitors,arandr,video-display
Audio Mixer,pavucontrol,audio-volume-high
Network and VPN,nm-connection-editor,network-wireless
Lockscreen Themes,gtk-launch mint-lock-explorer,system-lock-screen
^sep()
Wallpapers,^checkout(wallpapers),preferences-desktop-wallpaper
^sep()
Reload i3 Config,i3-msg reload,view-refresh

^tag(wallpapers)
Default Eclipse,feh --bg-fill '$HOME/.config/i3/wallpaper.jpg',preferences-desktop-wallpaper
^sep()
${wallpapers}" | jgmenu --simple --at-pointer >/dev/null 2>&1 &
