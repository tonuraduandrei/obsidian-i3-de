#!/usr/bin/env bash
current=$(powerprofilesctl get 2>/dev/null)

p_save="[SAVER]"
p_bal="[BALANCED]"
p_perf="[PERF]"

[[ "$current" == "power-saver" ]] && p_save="[*SAVER*]"
[[ "$current" == "balanced" ]]    && p_bal="[*BALANCED*]"
[[ "$current" == "performance" ]] && p_perf="[*PERF*]"

jgmenu --simple << EOF
$p_save,powerprofilesctl set power-saver
$p_bal,powerprofilesctl set balanced
$p_perf,powerprofilesctl set performance
EOF

