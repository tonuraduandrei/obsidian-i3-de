#!/usr/bin/env bash
jgmenu --simple --config-file=<(cat ~/.config/jgmenu/jgmenurc; printf "\ncolor_menu_border = #FF2A6D 100\ncolor_sel_bg = #FF2A6D 100\n") << 'EOF'
[LOG OUT],i3-msg exit
[SLEEP],systemctl suspend
^sep()
[REBOOT],systemctl reboot
[POWER OFF],systemctl poweroff
EOF

