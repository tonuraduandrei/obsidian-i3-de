#!/usr/bin/env bash

# 1. Check if a reboot is required (Debian/Ubuntu/Mint, Fedora, Arch)
HEADER=""
if [[ -f /var/run/reboot-required ]] || \
   { command -v dnf >/dev/null 2>&1 && { dnf needs-restarting -r >/dev/null 2>&1; [[ $? -eq 1 ]]; }; } || \
   { command -v pacman >/dev/null 2>&1 && [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; }; then
    HEADER="^sep(<span foreground='#FF2A6D' weight='bold'>[!] REBOOT REQUIRED</span>)"
fi

# 2. Detect Lockscreen & Power Manager (systemd / elogind)
if command -v mint-lock >/dev/null 2>&1; then
    LOCK_CMD="mint-lock"
elif [[ -x "$HOME/.local/bin/mint-lock" ]]; then
    LOCK_CMD="$HOME/.local/bin/mint-lock"
else
    LOCK_CMD="$HOME/.local/bin/i3lock-expander"
fi

if command -v systemctl >/dev/null 2>&1; then
    SYS_CMD="systemctl"
else
    SYS_CMD="loginctl"
fi

# 3. Render Power Menu with Critical #FF2A6D Accent Override
{
    [[ -n "$HEADER" ]] && echo "$HEADER"
    cat << EOF
[LOCK],$LOCK_CMD
[SLEEP],$SYS_CMD suspend
^sep()
[LOG OUT],i3-msg exit
[REBOOT],^checkout(reboot)
[POWER OFF],^checkout(poweroff)
^tag(reboot)
^sep(Confirm Reboot?)
[!] Yes, Reboot,$SYS_CMD reboot
[<] Back,^back()
^tag(poweroff)
^sep(Confirm Power Off?)
[!] Yes, Power Off,$SYS_CMD poweroff
[<] Back,^back()
EOF
} | jgmenu --simple --config-file=<(cat ~/.config/jgmenu/jgmenurc; printf "\ncolor_menu_border = #FF2A6D\ncolor_sel_bg = #FF2A6D\n")

