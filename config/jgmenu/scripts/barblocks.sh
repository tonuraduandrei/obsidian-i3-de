#!/usr/bin/env bash

CFG="$HOME/.config/i3blocks/config"
SELF=$(realpath "$0" 2>/dev/null || echo "$0")
ACTION="$1"
TARGET="$2"

# Handle toggle / move actions via embedded Python
if [ -n "$ACTION" ] && [ -n "$TARGET" ]; then
    python3 - "$CFG" "$ACTION" "$TARGET" <<'PYEOF'
import sys, re

cfg_path, action, target = sys.argv[1], sys.argv[2], sys.argv[3]

with open(cfg_path, "r") as f:
    lines = f.readlines()

header = []
blocks = []
cur_name = None
cur_enabled = True
cur_lines = []

for line in lines:
    m_on = re.match(r'^\[([a-zA-Z0-9_-]+)\]\s*$', line)
    m_off = re.match(r'^#\s*\[([a-zA-Z0-9_-]+)\]\s*$', line)
    if m_on or m_off:
        if cur_name is not None:
            blocks.append((cur_name, cur_enabled, cur_lines))
        cur_name = m_on.group(1) if m_on else m_off.group(1)
        cur_enabled = bool(m_on)
        cur_lines = [line]
    elif cur_name is None:
        header.append(line)
    else:
        cur_lines.append(line)

if cur_name is not None:
    blocks.append((cur_name, cur_enabled, cur_lines))

idx = next((i for i, b in enumerate(blocks) if b[0] == target), None)
if idx is not None:
    name, enabled, blines = blocks[idx]
    if action == "toggle" and name != "settings":
        new_lines = []
        for l in blines:
            if enabled:
                # Always prepend '# ' to non-empty lines so existing comments become '# # ...'
                new_lines.append("# " + l if l.strip() else l)
            else:
                new_lines.append(re.sub(r'^#\s?', '', l, count=1))
        blocks[idx] = (name, not enabled, new_lines)
    elif action == "up" and idx > 0:
        blocks[idx - 1], blocks[idx] = blocks[idx], blocks[idx - 1]
    elif action == "down" and idx < len(blocks) - 1:
        blocks[idx + 1], blocks[idx] = blocks[idx], blocks[idx + 1]

with open(cfg_path, "w") as f:
    f.writelines(header)
    for _, _, blines in blocks:
        f.writelines(blines)
PYEOF

    # Restart i3bar cleanly without hardcoding bar_id or transparency flags
    killall -q i3bar 2>/dev/null
    i3-msg reload >/dev/null 2>&1
    sleep 0.15
    setsid -f "$SELF" >/dev/null 2>&1
    exit 0
fi

# Render jgmenu CSV
MENU="^sep(Bar Modules)\n"
SUBMENUS=""

while IFS=: read -r NAME STATE; do
    [ -z "$NAME" ] && continue
    if [ "$STATE" = "on" ]; then
        MENU+="[*] $NAME,^checkout(blk_$NAME)\n"
        SUBMENUS+="^tag(blk_$NAME)\n"
        SUBMENUS+="^sep($NAME)\n"
        if [ "$NAME" != "settings" ]; then
            SUBMENUS+="[X] Hide $NAME,setsid -f '$SELF' toggle $NAME\n"
        fi
    else
        MENU+="[ ] $NAME (Hidden),^checkout(blk_$NAME)\n"
        SUBMENUS+="^tag(blk_$NAME)\n"
        SUBMENUS+="^sep($NAME)\n"
        SUBMENUS+="[+] Show $NAME,setsid -f '$SELF' toggle $NAME\n"
    fi
    SUBMENUS+="[^] Move Left,setsid -f '$SELF' up $NAME\n"
    SUBMENUS+="[v] Move Right,setsid -f '$SELF' down $NAME\n"
    SUBMENUS+="[<] Back,^back()\n"
done < <(python3 - "$CFG" <<'PYEOF'
import sys, re
with open(sys.argv[1]) as f:
    for line in f:
        m_on = re.match(r'^\[([a-zA-Z0-9_-]+)\]\s*$', line)
        m_off = re.match(r'^#\s*\[([a-zA-Z0-9_-]+)\]\s*$', line)
        if m_on:
            print(f"{m_on.group(1)}:on")
        elif m_off:
            print(f"{m_off.group(1)}:off")
PYEOF
)

MENU+="^sep()\n"
MENU+="[~] Reload i3 Bar,killall -q i3bar; i3-msg reload >/dev/null 2>&1\n"

# If stdout is a pipe (called via ^pipe in settings.sh), output raw CSV; otherwise launch jgmenu
if [ ! -t 1 ]; then
    printf "%b%b" "$MENU" "$SUBMENUS"
else
    printf "%b%b" "$MENU" "$SUBMENUS" | jgmenu --simple
fi

