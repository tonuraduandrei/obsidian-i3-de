#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REMOVE_MINT_LOCK=false
REMOVE_SDDM_PIXIE=false

for arg in "$@"; do
    case "$arg" in
        --remove-mint-lock)
            REMOVE_MINT_LOCK=true
            ;;
        --remove-sddm-pixie|--with-sddm-pixie)
            REMOVE_SDDM_PIXIE=true
            ;;
        --all)
            REMOVE_MINT_LOCK=true
            REMOVE_SDDM_PIXIE=true
            ;;
        -h|--help)
            echo "Usage: ./uninstall.sh [OPTIONS]"
            echo "  --remove-mint-lock   Remove mint-lock & theme explorer"
            echo "  --remove-sddm-pixie  Remove Pixie SDDM theme & restore previous display manager"
            echo "  --all                Full cleanup (mint-lock + SDDM Pixie)"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Usage: ./uninstall.sh [--remove-mint-lock] [--remove-sddm-pixie] [--all]"
            exit 1
            ;;
    esac
done

PURPLE='\033[1;35m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${PURPLE}====================================================${NC}"
echo -e "${PURPLE}          Obsidian i3 DE — Uninstaller              ${NC}"
echo -e "${PURPLE}====================================================${NC}"
echo ""

read -rp "Are you sure you want to uninstall Obsidian i3 DE? [y/N]: " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Uninstallation cancelled.${NC}"
    exit 0
fi

# 1. Remove every config directory copied from $REPO_DIR/config/* plus obsidian-i3-de
echo -e "\n${CYAN}[1/4] Removing Obsidian i3 DE configuration directories...${NC}"
if [ -d "$REPO_DIR/config" ]; then
    for dir in "$REPO_DIR"/config/*; do
        name=$(basename "$dir")
        if [ -e "$HOME/.config/$name" ] || [ -L "$HOME/.config/$name" ]; then
            rm -rf "$HOME/.config/$name"
            echo "  Removed ~/.config/$name"
        fi
    done
fi

if [ -d "$HOME/.config/obsidian-i3-de" ]; then
    rm -rf "$HOME/.config/obsidian-i3-de"
    echo "  Removed ~/.config/obsidian-i3-de"
fi

# Clean up runtime/temp state files
rm -f /tmp/obsidian-bat-state /tmp/obsidian-cover.jpg /tmp/obsidian-art-* \
      "${XDG_RUNTIME_DIR:-/tmp}/x11_ffmpeg_rec.pid" "${XDG_RUNTIME_DIR:-/tmp}/x11_ffmpeg_rec.pid.out" 2>/dev/null || true
rm -f "$HOME/.config/greenclip.toml" "$HOME/.cache/greenclip.history" 2>/dev/null || true
rm -rf /tmp/greenclip 2>/dev/null || true

# 2. Remove themes, icons, and optionally mint-lock
echo -e "\n${CYAN}[2/4] Removing themes, icons, and optional components...${NC}"
rm -rf "$HOME/.local/share/themes/Adwaita-AMOLED"
rm -rf "$HOME/.local/share/icons/Dracula"
if [ "$REMOVE_MINT_LOCK" = true ] || [ -d "$HOME/.local/share/mint-lock" ] || [ -f "$HOME/.local/bin/mint-lock" ]; then
    rm -rf "$HOME/.config/mint-lock"
    rm -rf "$HOME/.local/share/mint-lock"
    rm -f  "$HOME/.local/bin/mint-lock"
    rm -f  "$HOME/.local/share/applications/mint-lock-explorer.desktop"
    command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
    echo "  Removed mint-lock, Adwaita-AMOLED, and Dracula icons."
else
    echo "  Removed Adwaita-AMOLED and Dracula icons."
fi

# 3. Revert system-level battery threshold, Bluetooth & SDDM settings
echo -e "\n${CYAN}[3/4] Reverting system-level rules (requires sudo)...${NC}"
if [ -f /etc/tmpfiles.d/battery-threshold.conf ]; then
    sudo rm -f /etc/tmpfiles.d/battery-threshold.conf
    echo "  Removed /etc/tmpfiles.d/battery-threshold.conf"
fi

if [ -f /etc/bluetooth/main.conf ]; then
    sudo sed -i 's/^Experimental = true/#Experimental = false/' /etc/bluetooth/main.conf 2>/dev/null || true
    sudo sed -i 's/^AutoEnable=false/#AutoEnable=true/' /etc/bluetooth/main.conf 2>/dev/null || true
    echo "  Reverted Experimental & AutoEnable flags in /etc/bluetooth/main.conf"
fi
pkill -9 -x greenclip 2>/dev/null || true
if [ -f /usr/local/bin/greenclip ]; then
    sudo rm -f /usr/local/bin/greenclip
    echo "  Removed /usr/local/bin/greenclip"
fi
if [ "$REMOVE_SDDM_PIXIE" = true ] || [ -f /etc/sddm.conf.d/10-pixie.conf ] || [ -f /etc/sddm.conf.d/20-disable-vkeyboard.conf ] || [ -d /usr/share/sddm/themes/pixie ]; then
    if [ -f /etc/sddm.conf.d/10-pixie.conf ]; then
        sudo rm -f /etc/sddm.conf.d/10-pixie.conf
        echo "  Removed /etc/sddm.conf.d/10-pixie.conf"
    fi
    if [ -f /etc/sddm.conf.d/20-disable-vkeyboard.conf ]; then
        sudo rm -f /etc/sddm.conf.d/20-disable-vkeyboard.conf
        echo "  Removed /etc/sddm.conf.d/20-disable-vkeyboard.conf"
    fi
    if [ -f "/usr/share/sddm/faces/$USER.face.icon" ]; then
        sudo rm -f "/usr/share/sddm/faces/$USER.face.icon"
        echo "  Removed /usr/share/sddm/faces/$USER.face.icon"
    fi
    if [ -d /usr/share/sddm/themes/pixie ]; then
        sudo rm -rf /usr/share/sddm/themes/pixie
        echo "  Removed /usr/share/sddm/themes/pixie"
    fi

    # If --with-sddm-pixie was explicitly passed and another DM is installed, switch back
    if [ "$REMOVE_SDDM_PIXIE" = true ]; then
        for dm in lightdm gdm gdm3 lxdm; do
            if systemctl list-unit-files "${dm}.service" >/dev/null 2>&1; then
                sudo systemctl disable sddm.service 2>/dev/null || true
                sudo systemctl enable "${dm}.service" 2>/dev/null || true
                echo "  Switched display manager back to $dm"
                break
            fi
        done
    fi
fi

# 4. Restore the most recent ~/.config-backup-YYYYMMDD_HHMMSS
echo -e "\n${CYAN}[4/4] Checking for ~/.config backups...${NC}"
LATEST_BACKUP=$(ls -dt "$HOME"/.config-backup-* 2>/dev/null | head -n 1 || true)

if [ -n "$LATEST_BACKUP" ] && [ -d "$LATEST_BACKUP" ]; then
    echo -e "  Found backup: ${GREEN}$LATEST_BACKUP${NC}"
    read -rp "  Restore backed-up configs to ~/.config? [Y/n]: " restore_confirm
    if [[ ! "$restore_confirm" =~ ^[Nn]$ ]]; then
        cp -a "$LATEST_BACKUP"/. "$HOME/.config/"
        echo -e "  ${GREEN}Backup restored successfully!${NC}"
        read -rp "  Delete the backup folder ($LATEST_BACKUP)? [y/N]: " del_bak
        if [[ "$del_bak" =~ ^[Yy]$ ]]; then
            rm -rf "$LATEST_BACKUP"
            echo "  Backup folder deleted."
        fi
    fi
else
    echo -e "  ${YELLOW}No ~/.config-backup-* directory found. Skipping restore.${NC}"
fi

echo -e "\n${PURPLE}====================================================${NC}"
echo -e "${GREEN}Obsidian i3 DE has been uninstalled.${NC}"
echo -e "Note: Installed system packages (i3, rofi, kitty, etc.) were kept."
echo -e "Log out or restart your session to apply changes."
echo -e "${PURPLE}====================================================${NC}"
