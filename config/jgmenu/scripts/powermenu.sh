#!/usr/bin/env bash

# Check if a reboot is required (Debian/Ubuntu/Mint, Fedora, Arch)
#!/usr/bin/env bash

# Check if a reboot is required (Debian/Ubuntu/Mint, Fedora, Arch)
HEADER=""
if [[ -f /var/run/reboot-required ]] || \
   { command -v dnf >/dev/null 2>&1 && { dnf needs-restarting -r >/dev/null 2>&1; [[ $? -eq 1 ]]; }; } || \
   { command -v pacman >/dev/null 2>&1 && [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; }; then
    HEADER="^sep(<span foreground='#FF2A6D' weight='bold'>[!] REBOOT REQUIRED</span>)"
fi

{
    [[ -n "$HEADER" ]] && echo "$HEADER"
    cat << 'EOF'
[LOCK],~/.local/bin/i3lock-expander
[SLEEP],systemctl suspend
^sep()
[LOG OUT],i3-msg exit
[REBOOT],^checkout(reboot)
[POWER OFF],^checkout(poweroff)

^tag(reboot)
[!] Confirm Reboot,systemctl reboot
[X] Cancel,

^tag(poweroff)
[!] Confirm Power Off,systemctl poweroff
[X] Cancel,
EOF
} | jgmenu --simple --config-file=<(cat ~/.config/jgmenu/jgmenurc; echo "color_menu_border = #FF2A6D"; echo "color_sel_bg = #FF2A6D")

