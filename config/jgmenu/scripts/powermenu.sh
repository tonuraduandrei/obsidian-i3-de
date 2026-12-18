#!/usr/bin/env bash

# Kill any existing hung jgmenu instances
pkill -x jgmenu 2>/dev/null || true

# 1. Check if a reboot is required (Debian/Ubuntu/Mint, Fedora, Arch)
HEADER=""
if [[ -f /var/run/reboot-required ]] || \
   { command -v dnf >/dev/null 2>&1 && { dnf needs-restarting -r >/dev/null 2>&1; [[ $? -eq 1 ]]; }; } || \
   { command -v pacman >/dev/null 2>&1 && [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; }; then
    HEADER="^sep(<span foreground='#FF2A6D' weight='bold'>[!] REBOOT REQUIRED</span>)"
fi

# 2. Detect Lockscreen (resolve full path so jgmenu always finds ~/.local/bin)
if [[ -x "$HOME/.local/bin/mint-lock" ]]; then
    LOCK_CMD="$HOME/.local/bin/mint-lock"
elif command -v mint-lock >/dev/null 2>&1; then
    LOCK_CMD="$(command -v mint-lock)"
elif [[ -x "$HOME/.local/bin/i3lock-expander" ]]; then
    LOCK_CMD="$HOME/.local/bin/i3lock-expander"
elif command -v i3lock >/dev/null 2>&1; then
    LOCK_CMD="i3lock -c 000000"
else
    LOCK_CMD="loginctl lock-session"
fi

# 3. Detect Power Manager (systemd / elogind)
if command -v systemctl >/dev/null 2>&1; then
    SYS_CMD="systemctl"
else
    SYS_CMD="loginctl"
fi

# 4. Detect Logout Command
if pgrep -x "i3" >/dev/null; then
    LOGOUT_CMD="i3-msg exit"
elif pgrep -x "openbox" >/dev/null; then
    LOGOUT_CMD="openbox --exit"
else
    LOGOUT_CMD="$SYS_CMD terminate-user $USER"
fi

# 5. Render Power Menu
{
    [[ -n "$HEADER" ]] && echo "$HEADER"
    cat << EOF
[LOCK],$LOCK_CMD
[SLEEP],$SYS_CMD suspend
^sep()
[LOG OUT],$LOGOUT_CMD
[REBOOT],^checkout(reboot)
[POWER OFF],^checkout(poweroff)

^tag(reboot)
^sep(Confirm Reboot?)
[!] Yes - Reboot,$SYS_CMD reboot
[<] Back,^back()

^tag(poweroff)
^sep(Confirm Power Off?)
[!] Yes - Power Off,$SYS_CMD poweroff
[<] Back,^back()
EOF
} | jgmenu --simple --config-file=<(cat ~/.config/jgmenu/jgmenurc 2>/dev/null; printf "\ncolor_menu_border = #FF2A6D\ncolor_sel_bg = #FF2A6D\n")

