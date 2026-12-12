#!/usr/bin/env bash

# Helper function for root cleanup (reused by both --root-clean and terminal mode)
run_root_clean() {
    if command -v apt-get &>/dev/null; then
        apt-get clean && apt-get autoremove --purge -y
    elif command -v pacman &>/dev/null; then
        pacman -Sc --noconfirm
        orphans=$(pacman -Qtdq)
        [[ -n "$orphans" ]] && pacman -Rns $orphans --noconfirm
    elif command -v dnf &>/dev/null; then
        dnf clean all && dnf autoremove -y
    elif command -v zypper &>/dev/null; then
        zypper clean --all
    fi

    rm -rf /var/crash/*
    command -v journalctl &>/dev/null && journalctl --vacuum-time=3d
    find /var/log -type f \( -name "*.gz" -o -name "*.1" -o -name "*.old" \) -delete
}

# Helper function for user cleanup
run_user_clean() {
    find "$HOME/.cache" -mindepth 1 -not -type s -not -name "*.lock" -delete 2>/dev/null
    find "$HOME/.local/share/Trash/files" "$HOME/.local/share/Trash/info" -mindepth 1 -delete 2>/dev/null
    command -v notify-send &>/dev/null && notify-send "Obsidian Maintenance" "System & user caches purged."
}

# 1. Root cleanup task executed via ~/.config/rofi/scripts/sudo.sh
if [[ "$1" == "--root-clean" ]]; then
    run_root_clean
    exit 0
fi

# 2. Clean-only handler using Rofi sudo prompt
if [[ "$1" == "--run-clean" ]]; then
    if "$HOME/.config/rofi/scripts/sudo.sh" "Authenticate to purge system caches, crash reports & old logs" "$0" --root-clean; then
        run_user_clean
    fi
    exit 0
fi

# 3. Terminal runner for Update (and optional Clean)
if [[ "$1" == "--term-update" || "$1" == "--term-update-clean" ]]; then
    echo -e "\e[1;35m=== Updating System Packages ===\e[0m"
    if command -v apt-get &>/dev/null; then
        sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y && sudo apt autoclean
    elif command -v pacman &>/dev/null; then
        sudo pacman -Syu --noconfirm
        command -v yay &>/dev/null && yay -Sua --noconfirm
        command -v paru &>/dev/null && paru -Sua --noconfirm
    elif command -v dnf &>/dev/null; then
        sudo dnf upgrade --refresh -y && sudo dnf autoremove -y
    elif command -v zypper &>/dev/null; then
        sudo zypper refresh && sudo zypper update -y
    fi

    if command -v flatpak &>/dev/null; then
        echo -e "\n\e[1;35m=== Updating Flatpaks ===\e[0m"
        flatpak update -y && flatpak uninstall --unused -y
    fi

    if command -v pipx &>/dev/null; then
        echo -e "\n\e[1;35m=== Upgrading Pipx Packages ===\e[0m"
        pipx upgrade-all
    fi

    if [[ "$1" == "--term-update-clean" ]]; then
        echo -e "\n\e[1;35m=== Deep Cleaning System & User Caches ===\e[0m"
        sudo "$0" --root-clean
        run_user_clean
    fi

    pkill -RTMIN+10 i3blocks 2>/dev/null || true
    echo -e "\n\e[1;95m=== All Tasks Complete! Press Enter to close ===\e[0m"
    read -r
    exit 0
fi

# 4. Calculate user junk size & output jgmenu items
JUNK_SZ=$(LC_ALL=C du -shc "$HOME/.cache" "$HOME/.local/share/Trash/files" 2>/dev/null | tail -n1 | cut -f1)
[[ -z "$JUNK_SZ" ]] && JUNK_SZ="0B"
SCRIPT_PATH="$HOME/.config/jgmenu/scripts/system-maintenance.sh"

cat <<MENU
^tag(maintenance)
^sep(Maintenance)
[U] Update All,setsid -f kitty --class obsidian-float -T "System Update" "$SCRIPT_PATH" --term-update
[C] Deep Clean ($JUNK_SZ),"$SCRIPT_PATH" --run-clean
[A] Update &amp; Clean All,setsid -f kitty --class obsidian-float -T "Update & Clean" "$SCRIPT_PATH" --term-update-clean
MENU
