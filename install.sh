#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d_%H%M%S)"
WITH_MINT_LOCK=false
WITH_SDDM_PIXIE=false
for arg in "$@"; do
    case "$arg" in
        --with-mint-lock)
            WITH_MINT_LOCK=true
            ;;
        --with-sddm-pixie)
            WITH_SDDM_PIXIE=true
            ;;
        --all)
            WITH_MINT_LOCK=true
            WITH_SDDM_PIXIE=true
            ;;
        -h|--help)
            echo "Usage: ./install.sh [--with-mint-lock] [--with-sddm-pixie] [--all]"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Usage: ./install.sh [--with-mint-lock] [--with-sddm-pixie] [--all]"
            exit 1
            ;;
    esac
done
echo "==> Detecting package manager and installing dependencies..."
if command -v apt >/dev/null 2>&1; then
    sudo apt update
    sudo apt install -y i3 i3blocks i3lock curl jgmenu rofi kitty btop picom dunst feh nemo \
        flameshot maim slop xdotool xclip lxappearance pavucontrol arandr redshift \
        network-manager-gnome playerctl brightnessctl \
        xfonts-terminus python3 python3-gi gir1.2-gtk-3.0 gir1.2-webkit2-4.1 gir1.2-notify-0.7 \
        python3-pam python3-xlib bluez \
        ffmpeg libnotify-bin xdg-utils x11-xserver-utils
    sudo apt install -y simplescreenrecorder 2>/dev/null || echo "NOTE: simplescreenrecorder unavailable in apt; built-in Ctrl+Alt+Shift+R ffmpeg recorder is ready."
elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Syu --needed --noconfirm i3-wm i3blocks i3lock curl rofi kitty btop \
        picom dunst feh nemo flameshot maim slop xdotool xclip lxappearance \
        pavucontrol arandr redshift network-manager-applet playerctl \
        brightnessctl terminus-font python python-gobject gtk3 webkit2gtk-4.1 \
        python-pam python-xlib bluez bluez-utils ffmpeg \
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
    FEDORA_VER=$(rpm -E %fedora)
    HOST="mirrors.rpmfusion.org"
    sudo dnf install -y \
        "https://${HOST}/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
        "https://${HOST}/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm" 2>/dev/null || true
    sudo dnf install -y i3 i3blocks i3lock curl jgmenu rofi kitty btop picom dunst feh nemo \
        flameshot maim slop xdotool xclip lxappearance pavucontrol arandr redshift \
        network-manager-applet nm-connection-editor playerctl brightnessctl \
        terminus-fonts terminus-fonts-legacy-x11 python3 python3-pip python3-gobject \
        gtk3 webkit2gtk4.1 python3-xlib bluez ffmpeg-free libnotify xdg-utils xrandr
    sudo dnf install -y python3-pam 2>/dev/null || python3 -m pip install --user --break-system-packages python-pam 2>/dev/null || true
    sudo dnf install -y simplescreenrecorder 2>/dev/null || echo "NOTE: simplescreenrecorder requires RPM Fusion Free on Fedora."
else
    echo "Unsupported package manager. Please install dependencies manually from DEPENDENCIES.md."
    exit 1
fi
echo "==> Installing greenclip clipboard daemon..."
if ! command -v greenclip >/dev/null 2>&1; then
    ARCH="$(uname -m)"
    if [ "$ARCH" = "x86_64" ]; then
        TMP_GREENCLIP=$(mktemp)
        if curl -fsSL "https://github.com/erebe/greenclip/releases/download/v4.2/greenclip" -o "$TMP_GREENCLIP" && head -c 4 "$TMP_GREENCLIP" | grep -q $'\x7fELF'; then
            sudo install -m 755 "$TMP_GREENCLIP" /usr/local/bin/greenclip
            echo "    Installed greenclip v4.2 to /usr/local/bin/greenclip."
        else
            echo "WARNING: Failed to download valid greenclip binary."
        fi
        rm -f "$TMP_GREENCLIP"
    elif command -v pacman >/dev/null 2>&1; then
        if command -v yay >/dev/null 2>&1; then
            yay -S --needed --noconfirm rofi-greenclip || true
        elif command -v paru >/dev/null 2>&1; then
            paru -S --needed --noconfirm rofi-greenclip || true
        fi
    else
        echo "WARNING: No prebuilt greenclip binary for $ARCH. Build from source: https://github.com/erebe/greenclip"
    fi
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
if [ ! -f "$HOME/.config/greenclip.toml" ]; then
    cat <<EOF > "$HOME/.config/greenclip.toml"
[greenclip]
  blacklisted_applications = []
  enable_image_support = false
  history_file = "$HOME/.cache/greenclip.history"
  image_cache_directory = "/tmp/greenclip"
  max_history_length = 200
  max_selection_size_bytes = 0
  static_history = []
  trim_space_from_selection = true
  use_primary_selection_as_input = false
EOF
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

if [ "$WITH_MINT_LOCK" = true ]; then
    if [ -d "$HOME/.config/mint-lock" ]; then
        cp -r "$HOME/.config/mint-lock" "$BACKUP_DIR/"
    fi

    echo "==> Installing mint-lock (--with-mint-lock)..."
    if [ -d "$REPO_DIR/mint-lock/app" ]; then
        mkdir -p "$HOME/.local/bin" "$HOME/.local/share/mint-lock/designs" "$HOME/.config/mint-lock" "$HOME/.local/share/applications"
        cp -r "$REPO_DIR/mint-lock/app" "$HOME/.local/share/mint-lock/"
        ln -sfn "$HOME/.local/share/mint-lock/app/web/lib" "$HOME/.local/share/mint-lock/lib"
        [ -f "$REPO_DIR/mint-lock/config.json" ] && [ ! -f "$HOME/.config/mint-lock/config.json" ] && cp "$REPO_DIR/mint-lock/config.json" "$HOME/.config/mint-lock/"
        [ -f "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" ] && cp "$REPO_DIR/mint-lock/mint-lock-explorer.desktop" "$HOME/.local/share/applications/"
        sed -i '1s|^#!/usr/bin/env python3.*|#!/usr/bin/python3|' "$HOME/.local/share/mint-lock/app/bin/mint-lock" 2>/dev/null || true
        ln -sf "$HOME/.local/share/mint-lock/app/bin/mint-lock" "$HOME/.local/bin/mint-lock"
        chmod +x "$HOME/.local/share/mint-lock/app/bin/mint-lock"
    fi
else
    sed -i 's|exec --no-startup-id ~/.local/bin/mint-lock lock|exec --no-startup-id i3lock -c 080510|' "$HOME/.config/i3/config"
fi

echo "==> Installing Adwaita-AMOLED theme and Dracula icons..."
[ -d "$REPO_DIR/themes/Adwaita-AMOLED" ] && cp -r "$REPO_DIR/themes/Adwaita-AMOLED" "$HOME/.local/share/themes/"
[ -d "$REPO_DIR/icons/Dracula" ] && cp -r "$REPO_DIR/icons/Dracula" "$HOME/.local/share/icons/"

echo "==> Configuring passwordless battery charge threshold..."
GRP=$(getent group wheel >/dev/null && echo wheel || echo sudo)

sudo tee /etc/udev/rules.d/99-battery-threshold.rules >/dev/null <<EOF
SUBSYSTEM=="power_supply", KERNEL=="BAT*", RUN+="/bin/chmod 0664 /sys/class/power_supply/%k/charge_control_end_threshold", RUN+="/bin/chgrp $GRP /sys/class/power_supply/%k/charge_control_end_threshold"
EOF

sudo tee /etc/tmpfiles.d/battery-threshold.conf >/dev/null <<EOF
z /sys/class/power_supply/BAT*/charge_control_end_threshold 0664 root $GRP -
EOF

sudo udevadm control --reload-rules 2>/dev/null || true
sudo udevadm trigger --subsystem-match=power_supply 2>/dev/null || true
sudo systemd-tmpfiles --create /etc/tmpfiles.d/battery-threshold.conf 2>/dev/null || true

# Make all shell and Python scripts executable and pin GTK/WebKit2 scripts to system Python
find "$HOME/.config/i3" "$HOME/.config/i3blocks" "$HOME/.config/jgmenu" "$HOME/.config/rofi" \
    -type f \( -name "*.sh" -o -name "*.py" \) -exec chmod +x {} + 2>/dev/null || true
find "$HOME/.config/i3" "$HOME/.config/i3blocks" "$HOME/.config/jgmenu" "$HOME/.config/rofi" \
    -type f -name "*.py" -exec sed -i '1s|^#!/usr/bin/env python3.*|#!/usr/bin/python3|' {} + 2>/dev/null || true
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
    printf "[General]\nExperimental = true\n\n[Policy]\nAutoEnable=false\n" | sudo tee /etc/bluetooth/main.conf >/dev/null
fi
sudo systemctl enable bluetooth.service 2>/dev/null || true
echo "==> Done! Backup saved at: $BACKUP_DIR"

if [ "$WITH_SDDM_PIXIE" = true ]; then
    echo "==> Installing SDDM and Pixie theme..."
    if command -v apt >/dev/null 2>&1; then
        sudo apt install -y sddm git
        sudo apt install -y qml6-module-qtquick-controls qml6-module-qtquick-layouts \
            qml6-module-qtquick-effects qml6-module-qt5compat-graphicaleffects \
            libqt6svg6 2>/dev/null || true
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm sddm qt6-svg qt6-declarative qt6-5compat git
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y sddm qt6-qtsvg qt6-qtdeclarative qt6-qt5compat git
    fi

    for dm in lightdm gdm gdm3 lxdm; do
        if systemctl is-enabled "$dm" >/dev/null 2>&1; then
            sudo systemctl disable "$dm" 2>/dev/null || true
        fi
    done
    sudo systemctl enable -f sddm.service 2>/dev/null || true
    sudo systemctl set-default graphical.target 2>/dev/null || true

    # Clone and install Pixie SDDM theme (auto-selects Qt6 main vs Qt5 branch)
    PIXIE_TMP=$(mktemp -d)
    PIXIE_BRANCH="main"
    if command -v apt >/dev/null 2>&1 && ! apt-cache show qml6-module-qtquick-controls >/dev/null 2>&1; then
        PIXIE_BRANCH="qt5"
        sudo apt install -y qml-module-qtgraphicaleffects qml-module-qtquick-controls2 libqt5svg5 2>/dev/null || true
    fi

    if git clone --depth 1 -b "$PIXIE_BRANCH" https://github.com/xCaptaiN09/pixie-sddm.git "$PIXIE_TMP/pixie-sddm"; then
        sudo mkdir -p /usr/share/sddm/themes
        sudo rm -rf /usr/share/sddm/themes/pixie
        sudo cp -r "$PIXIE_TMP/pixie-sddm" /usr/share/sddm/themes/pixie
        sudo rm -rf /usr/share/sddm/themes/pixie/.git

        # Sync Obsidian wallpaper & AMOLED purple theme settings
        if [ -f "$HOME/.config/i3/wallpaper.jpg" ] && [ -f /usr/share/sddm/themes/pixie/theme.conf ]; then
            sudo cp "$HOME/.config/i3/wallpaper.jpg" /usr/share/sddm/themes/pixie/assets/background.jpg 2>/dev/null || true
            sudo sed -i -E 's|^background=.*|background=assets/background.jpg|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
            sudo sed -i -E 's|^accentColor=.*|accentColor=#9D4EDD|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
            sudo sed -i -E 's|^backgroundColor=.*|backgroundColor=#080510|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
            sudo sed -i -E 's|^textColor=.*|textColor=#F3E8FF|' /usr/share/sddm/themes/pixie/theme.conf 2>/dev/null || true
        fi

        # Set Pixie as the active SDDM theme and disable virtual keyboard
        sudo mkdir -p /etc/sddm.conf.d
        printf "[Theme]\nCurrent=pixie\n" | sudo tee /etc/sddm.conf.d/10-pixie.conf >/dev/null
        printf "[General]\nInputMethod=\n" | sudo tee /etc/sddm.conf.d/20-disable-vkeyboard.conf >/dev/null

        # Install avatar directly to SDDM's system faces directory and clean up home copies
        AVATAR_SRC=""
        if [ -f "$HOME/Desktop/.face" ]; then
            AVATAR_SRC="$HOME/Desktop/.face"
        elif [ -f "$HOME/.face" ]; then
            AVATAR_SRC="$HOME/.face"
        elif [ -f "$HOME/.face.icon" ]; then
            AVATAR_SRC="$HOME/.face.icon"
        fi

        if [ -n "$AVATAR_SRC" ]; then
            sudo mkdir -p /usr/share/sddm/faces
            sudo cp "$AVATAR_SRC" "/usr/share/sddm/faces/$USER.face.icon"
            sudo cp "$AVATAR_SRC" /usr/share/sddm/themes/pixie/assets/avatar.jpg && sudo chmod 644 "/usr/share/sddm/faces/$USER.face.icon" /usr/share/sddm/themes/pixie/assets/avatar.jpg
            rm -f "$HOME/.face" "$HOME/.face.icon"
            echo "    Configured SDDM user avatar in /usr/share/sddm/faces/ and removed home .face files."
        else
            echo "NOTE: ~/Desktop/.face not found; skipped SDDM avatar setup."
        fi

        echo "    Pixie SDDM theme ($PIXIE_BRANCH) installed and enabled."
    else
        echo "WARNING: Failed to clone pixie-sddm. Check your network connection."
    fi
    rm -rf "$PIXIE_TMP"
fi

echo "    Log out and select 'i3' from your display manager (or run 'startx')."
