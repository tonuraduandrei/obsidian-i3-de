#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d_%H%M%S)"

echo "==> Detecting package manager and installing dependencies..."
if command -v apt >/dev/null 2>&1; then
    sudo apt update
    sudo apt install -y i3 i3blocks jgmenu rofi kitty btop picom dunst feh nemo \
        maim slop xdotool xclip copyq lxappearance pavucontrol arandr \
        network-manager-gnome lxqt-policykit playerctl brightnessctl \
        xfonts-terminus python3 python3-gi gir1.2-webkit2-4.1
elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Syu --needed --noconfirm i3-wm i3blocks jgmenu rofi kitty btop \
        picom dunst feh nemo maim slop xdotool xclip copyq lxappearance \
        pavucontrol arandr network-manager-applet lxqt-policykit playerctl \
        brightnessctl terminus-font python python-gobject webkit2gtk-4.1
elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y i3 i3blocks jgmenu rofi kitty btop picom dunst feh nemo \
        maim slop xdotool xclip copyq lxappearance pavucontrol arandr \
        network-manager-applet lxqt-policykit playerctl brightnessctl \
        terminus-fonts python3 python3-gobject webkit2gtk4.1
else
    echo "Unsupported package manager. Please install dependencies manually from README.md."
fi

echo "==> Backing up existing configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR" "$HOME/.config" "$HOME/.local/share/themes" "$HOME/.local/share/icons"

for dir in "$REPO_DIR"/config/*; do
    name=$(basename "$dir")
    if [ -d "$HOME/.config/$name" ]; then
        cp -r "$HOME/.config/$name" "$BACKUP_DIR/"
    fi
    cp -r "$dir" "$HOME/.config/"
done

echo "==> Installing Adwaita-AMOLED theme and Dracula icons..."
[ -d "$REPO_DIR/themes/Adwaita-AMOLED" ] && cp -r "$REPO_DIR/themes/Adwaita-AMOLED" "$HOME/.local/share/themes/"
[ -d "$REPO_DIR/icons/Dracula" ] && cp -r "$REPO_DIR/icons/Dracula" "$HOME/.local/share/icons/"

echo "==> Installing mint-lock..."
if [ -d "$REPO_DIR/mint-lock/app" ]; then
    mkdir -p "$HOME/.local/bin" "$HOME/.local/share/mint-lock" "$HOME/.config/mint-lock" "$HOME/.local/share/applications"
    cp -r "$REPO_DIR/mint-lock/app" "$HOME/.local/share/mint-lock/"
    [ -f "$REPO_DIR/mint-lock/config.json" ] && cp "$REPO_DIR/mint-lock/config.json" "$HOME/.config/mint-lock/"
    [ -f "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" ] && cp "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" "$HOME/.local/share/applications/"
    ln -sf "$HOME/.local/share/mint-lock/app/bin/mint-lock" "$HOME/.local/bin/mint-lock"
    chmod +x "$HOME/.local/share/mint-lock/app/bin/mint-lock"
fi
echo "==> Configuring passwordless battery charge threshold..."
GRP=$(getent group wheel >/dev/null && echo wheel || echo sudo)

sudo rm -f /etc/udev/rules.d/99-battery-threshold.rules

sudo tee /etc/tmpfiles.d/battery-threshold.conf >/dev/null <<EOF
z /sys/class/power_supply/BAT*/charge_control_end_threshold 0664 root $GRP -
EOF

sudo systemd-tmpfiles --create /etc/tmpfiles.d/battery-threshold.conf 2>/dev/null || true
# Make all scripts executable
find "$HOME/.config/i3" "$HOME/.config/i3blocks" "$HOME/.config/jgmenu" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
find "$HOME/.config/i3" "$HOME/.config/i3blocks" "$HOME/.config/jgmenu" "$HOME/.config/rofi" -type f -name "*.sh" -exec chmod +x {} + 2>/dev/null || true
ln -sf "$HOME/.config/i3/wallpaper.jpg" "$HOME/.config/i3/current_wallpaper"
echo "==> Registering X11 session entry..."
sudo mkdir -p /usr/share/xsessions
sudo tee /usr/share/xsessions/obsidian-i3-de.desktop >/dev/null <<EOF
[Desktop Entry]
Name=Obsidian i3 DE
Comment=AMOLED black & neon purple i3 desktop environment
Exec=i3
TryExec=i3
Type=Application
DesktopNames=i3
EOF
echo "==> Done! Log out, select 'Obsidian i3 DE' on your display manager, and log in."
echo "==> Press Super + ? at any time to open the interactive Keybindings Cheatsheet."
