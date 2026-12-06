#!/usr/bin/env bash

jgmenu --simple --config-file=<(cat ~/.config/jgmenu/jgmenurc; echo "color_menu_border = #FF2A6D"; echo "color_sel_bg = #FF2A6D") << 'EOF'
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

