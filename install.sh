#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d_%H%M%S)"

echo "==> Detecting package manager and installing dependencies..."
if command -v apt >/dev/null 2>&1; then
    sudo apt update
    s    sudo apt install -y i3 i3blocks jgmenu rofi kitty btop picom dunst feh nemo \
        flameshot maim slop xdotool xclip copyq lxappearance pavucontrol arandr \
        network-manager-gnome playerctl brightnessctl \
        xfonts-terminus python3 python3-gi gir1.2-gtk-3.0 gir1.2-webkit2-4.1 \
        python3-pam python3-xlib bluez \
        ffmpeg simplescreenrecorder libnotify-bin xdg-utils x11-xserver-utils
elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Syu --needed --noconfirm i3-wm i3blocks rofi kitty btop \
        picom dunst feh nemo flameshot maim slop xdotool xclip copyq lxappearance \
        pavucontrol arandr network-manager-applet playerctl \
        brightnessctl terminus-font python python-gobject gtk3 webkit2gtk-4.1 \
        python-pam python-xlib bluez bluez-utils ffmpeg simplescreenrecorder \
        libnotify xdg-utils xorg-xrandr
    if ! command -v jgmenu >/dev/null 2>&1; then
        if command -v yay >/dev/null 2>&1; then
            yay -S --needed --noconfirm jgmenu
        elif command -v paru >/dev/null 2>&1; then
            paru -S --needed --noconfirm jgmenu
        else
            echo "WARNING: 'jgmenu' is in the Arch AUR. Install yay/paru and run: yay -S jgmenu"
        fi
    fi
elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y i3 i3blocks jgmenu rofi kitty btop picom dunst feh nemo \
        flameshot maim slop xdotool xclip copyq lxappearance pavucontrol arandr \
        network-manager-applet playerctl brightnessctl \
        terminus-fonts python3 python3-gobject gtk3 webkit2gtk4.1 \
        python3-xlib bluez ffmpeg-free libnotify xdg-utils xrandr
    sudo dnf install -y python3-pam 2>/dev/null || python3 -m pip install --user --break-system-packages python-pam 2>/dev/null || true
    sudo dnf install -y simplescreenrecorder 2>/dev/null || echo "NOTE: simplescreenrecorder requires RPM Fusion Free on Fedora."

    sudo dnf install -y simplescreenrecorder 2>/dev/null || echo "NOTE: simplescreenrecorder requires RPM Fusion Free on Fedora."
else
    echo "Unsupported package manager. Please install dependencies manually from DEPENDENCIES.md."
    exit 1
fi

echo "==> Detecting GPU/CPU for hardware video acceleration..."
GPU_INFO=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' || cat /proc/cpuinfo 2>/dev/null)

if echo "$GPU_INFO" | grep -qi "intel"; then
    echo "    Detected Intel graphics."
    if command -v apt >/dev/null 2>&1; then
        dpkg -s intel-media-va-driver >/dev/null 2>&1 || sudo apt install -y intel-media-va-driver 2>/dev/null || true
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Qi intel-media-driver >/dev/null 2>&1 || sudo pacman -S --needed --noconfirm intel-media-driver 2>/dev/null || true
    elif command -v dnf >/dev/null 2>&1; then
        rpm -q intel-media-driver >/dev/null 2>&1 || sudo dnf install -y intel-media-driver 2>/dev/null || true
    fi
elif echo "$GPU_INFO" | grep -qiE "amd|radeon"; then
    echo "    Detected AMD graphics."
    if command -v apt >/dev/null 2>&1; then
        dpkg -s mesa-va-drivers >/dev/null 2>&1 || sudo apt install -y mesa-va-drivers 2>/dev/null || true
    elif command -v pacman >/dev/null 2>&1; then
        pacman -Qi libva-mesa-driver >/dev/null 2>&1 || sudo pacman -S --needed --noconfirm libva-mesa-driver 2>/dev/null || true
    elif command -v dnf >/dev/null 2>&1; then
        rpm -q mesa-va-drivers >/dev/null 2>&1 || sudo dnf install -y mesa-va-drivers 2>/dev/null || true
    fi
elif echo "$GPU_INFO" | grep -qi "nvidia"; then
    echo "    Detected NVIDIA graphics (using existing proprietary/nouveau driver; ffmpeg will use nvenc/libx264)."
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

if [ -d "$HOME/.config/mint-lock" ]; then
    cp -r "$HOME/.config/mint-lock" "$BACKUP_DIR/"
fi
echo "==> Installing mint-lock..."
if [ -d "$REPO_DIR/mint-lock/app" ]; then
    mkdir -p "$HOME/.local/bin" "$HOME/.local/share/mint-lock/designs" "$HOME/.config/mint-lock" "$HOME/.local/share/applications"
    cp -r "$REPO_DIR/mint-lock/app" "$HOME/.local/share/mint-lock/"
    ln -sfn "$HOME/.local/share/mint-lock/app/web/lib" "$HOME/.local/share/mint-lock/lib"
    [ -f "$REPO_DIR/mint-lock/config.json" ] && [ ! -f "$HOME/.config/mint-lock/config.json" ] && cp "$REPO_DIR/mint-lock/config.json" "$HOME/.config/mint-lock/"
    [ -f "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" ] && cp "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" "$HOME/.local/share/applications/"
    ln -sf "$HOME/.local/share/mint-lock/app/bin/mint-lock" "$HOME/.local/bin/mint-lock"
    chmod +x "$HOME/.local/share/mint-lock/app/bin/mint-lock"
fi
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

# Make all shell and Python scripts executable
find "$HOME/.config/i3" "$HOME/.config/i3blocks" "$HOME/.config/jgmenu" "$HOME/.config/rofi" \
    -type f \( -name "*.sh" -o -name "*.py" \) -exec chmod +x {} + 2>/dev/null || true
ln -sf "$HOME/.config/i3/wallpaper.jpg" "$HOME/.config/i3/current_wallpaper"

# Set Nemo as default directory handler & enable first-boot welcome
xdg-mime default nemo.desktop inode/directory 2>/dev/null || true
mkdir -p "$HOME/.config/obsidian-i3-de"
[ ! -f "$HOME/.config/obsidian-i3-de/welcome.json" ] && printf '{\n  "show_on_startup": true\n}\n' > "$HOME/.config/obsidian-i3-de/welcome.json"

# Bluetooth
echo "==> Configuring Bluetooth daemon (radio off at boot)..."
sudo mkdir -p /etc/bluetooth
if [ -f /etc/bluetooth/main.conf ]; then
    if grep -q "^#\s*Experimental\s*=" /etc/bluetooth/main.conf; then
        sudo sed -i 's/^#\s*Experimental\s*=.*/Experimental = true/' /etc/bluetooth/main.conf
    elif ! grep -q "^Experimental\s*=" /etc/bluetooth/main.conf; then
        sudo sed -i '/^\[General\]/a Experimental = true' /etc/bluetooth/main.conf
    fi

    if grep -q "^#\s*AutoEnable\s*=" /etc/bluetooth/main.conf; then
        sudo sed -i 's/^#\s*AutoEnable\s*=.*/AutoEnable=false/' /etc/bluetooth/main.conf
    elif grep -q "^\[Policy\]" /etc/bluetooth/main.conf; then
        sudo sed -i '/^\[Policy\]/a AutoEnable=false' /etc/bluetooth/main.conf
    elif ! grep -q "^AutoEnable\s*=" /etc/bluetooth/main.conf; then
        printf "\n[Policy]\nAutoEnable=false\n" | sudo tee -a /etc/bluetooth/main.conf >/dev/null
    fi
else
    printf "[General]\nExperimental = true\n\n[Policy]\nAutoEnable=false\n" | sudo tee -a /etc/bluetooth/main.conf >/dev/null
fi

sudo rfkill unblock bluetooth 2>/dev/null || true
sudo systemctl enable --now bluetooth.service 2>/dev/null || true

# Remove custom obsidian-i3-de entry if present so only standard 'i3' appears
sudo rm -f /usr/share/xsessions/obsidian-i3-de.desktop

echo "==> Done! Log out, select 'i3' on your display manager, and log in."
echo "==> Press Super + ? (or click [?] in the bar) at any time to open the Keybindings Cheatsheet."

