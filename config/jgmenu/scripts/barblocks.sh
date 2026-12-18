#!/usr/bin/env bash

CFG="$HOME/.config/i3blocks/config"
SELF=$(realpath "$0" 2>/dev/null || echo "$0")
POS_FILE="${XDG_RUNTIME_DIR:-/tmp}/jgmenu-bar-modules.pos"

if [ $# -eq 1 ] && [ "$1" != "reload" ]; then
    OPEN_TAG="$1"
    ACTION=""
    TARGET=""
else
    OPEN_TAG=""
    ACTION="$1"
    TARGET="$2"
fi

reload_bar() {
    i3-msg restart >/dev/null 2>&1
}

# Handle reload, toggle, or move actions cleanly
if [ "$ACTION" = "reload" ]; then
    reload_bar
    exit 0
elif [ -n "$ACTION" ] && [ -n "$TARGET" ]; then
    /usr/bin/python3 - "$CFG" "$ACTION" "$TARGET" <<'PYEOF'
import sys, re

cfg_path, action, target = sys.argv[1], sys.argv[2], sys.argv[3]

with open(cfg_path, "r") as f:
    lines = f.readlines()

header = []
# Entries are (name, enabled, lines) where name=None marks immovable section headers
entries = []
cur_name = None
cur_enabled = True
cur_lines = []

for line in lines:
    m_on = re.match(r'^\[([a-zA-Z0-9_-]+)\]\s*$', line)
    m_off = re.match(r'^#\s*\[([a-zA-Z0-9_-]+)\]\s*$', line)
    m_sec = re.match(r'^#\s*(?:===|[0-9]+\.)', line)
    if m_on or m_off:
        if cur_name is not None:
            entries.append((cur_name, cur_enabled, cur_lines))
        cur_name = m_on.group(1) if m_on else m_off.group(1)
        cur_enabled = bool(m_on)
        cur_lines = [line]
    elif m_sec:
        if cur_name is not None:
            entries.append((cur_name, cur_enabled, cur_lines))
            cur_name = None
            cur_lines = []
        if not entries and not header:
            header.append(line)
        else:
            entries.append((None, True, [line]))
    elif cur_name is None:
        header.append(line)
    else:
        cur_lines.append(line)

if cur_name is not None:
    entries.append((cur_name, cur_enabled, cur_lines))

# Map only actual module indices for clean up/down swapping across section comments
mod_indices = [i for i, e in enumerate(entries) if e[0] is not None]
mod_pos = next((pos for pos, idx in enumerate(mod_indices) if entries[idx][0] == target), None)

if mod_pos is not None:
    idx = mod_indices[mod_pos]
    name, enabled, blines = entries[idx]
    if action == "toggle" and name != "settings":
        new_lines = []
        for l in blines:
            if enabled:
                new_lines.append("# " + l if l.strip() else l)
            else:
                new_lines.append(re.sub(r'^#\s?', '', l, count=1))
        entries[idx] = (name, not enabled, new_lines)
    elif action == "up" and mod_pos > 0:
        prev_idx = mod_indices[mod_pos - 1]
        entries[prev_idx], entries[idx] = entries[idx], entries[prev_idx]
    elif action == "down" and mod_pos < len(mod_indices) - 1:
        next_idx = mod_indices[mod_pos + 1]
        entries[next_idx], entries[idx] = entries[idx], entries[next_idx]

with open(cfg_path, "w") as f:
    f.writelines(header)
    for _, _, blines in entries:
        f.writelines(blines)
PYEOF

    reload_bar
    sleep 0.2
    pkill -x jgmenu 2>/dev/null || true
    setsid -f "$SELF" "$TARGET" >/dev/null 2>&1
    exit 0
fi

# Always keep MAIN_MENU first so jgmenu renders the full Bar Modules list
MAIN_MENU="^tag(main_modules)\n^sep(Bar Modules)\n"
SUBMENUS=""
TARGET_IDX=-1
CUR_IDX=0

while IFS=: read -r NAME STATE; do
    [ -z "$NAME" ] && continue
    [ "$NAME" = "$OPEN_TAG" ] && TARGET_IDX=$CUR_IDX

    if [ "$STATE" = "on" ]; then
        MAIN_MENU+="[*] $NAME,^checkout(blk_$NAME)\n"
        ITEM_SUB="^tag(blk_$NAME)\n^sep($NAME)\n"
        if [ "$NAME" != "settings" ]; then
            ITEM_SUB+="[X] Hide $NAME,setsid -f '$SELF' toggle $NAME\n"
        fi
    else
        MAIN_MENU+="[ ] $NAME (Hidden),^checkout(blk_$NAME)\n"
        ITEM_SUB="^tag(blk_$NAME)\n^sep($NAME)\n"
        ITEM_SUB+="[+] Show $NAME,setsid -f '$SELF' toggle $NAME\n"
    fi
    ITEM_SUB+="[^] Move Left,setsid -f '$SELF' up $NAME\n"
    ITEM_SUB+="[v] Move Right,setsid -f '$SELF' down $NAME\n"
    ITEM_SUB+="[<] Back,^back()\n"

    SUBMENUS+="$ITEM_SUB"
    CUR_IDX=$((CUR_IDX + 1))
done < <(/usr/bin/python3 - "$CFG" <<'PYEOF'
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

MAIN_MENU+="^sep()\n"
MAIN_MENU+="[~] Reload i3 Bar,$SELF reload\n"
OUTPUT="${MAIN_MENU}${SUBMENUS}"

# Output raw CSV only when piped by jgmenu (^pipe), not when invoked via i3blocks click ($BLOCK_BUTTON)
if [ -z "${BLOCK_BUTTON:-}" ] && [ ! -t 1 ]; then
    printf "%b" "$OUTPUT"
    exit 0
fi

pkill -x jgmenu 2>/dev/null || true

# Remember initial menu position on first open; reuse it when reopening so the menu stays anchored
if [ -z "$OPEN_TAG" ] || [ ! -f "$POS_FILE" ]; then
    eval "$(xdotool getmouselocation --shell 2>/dev/null || echo 'X=1200 Y=40')"
    MENU_X=$((X - 60))
    [ "$MENU_X" -lt 10 ] && MENU_X=10
    MENU_Y=32
    printf "MENU_X=%s\nMENU_Y=%s\n" "$MENU_X" "$MENU_Y" > "$POS_FILE"
else
    . "$POS_FILE"
fi

# Auto-select the edited row and open its submenu side-by-side with the main menu
if [ "$TARGET_IDX" -ge 0 ] && command -v xdotool >/dev/null 2>&1; then
    (
        sleep 0.12
        for ((i = 0; i <= TARGET_IDX; i++)); do
            xdotool key Down
        done
        xdotool key Right
    ) >/dev/null 2>&1 &
fi

printf "%b" "$OUTPUT" | jgmenu --simple --config-file=<(
    cat "$HOME/.config/jgmenu/jgmenurc" 2>/dev/null
    printf "\nat_pointer = 0\nmenu_margin_x = %s\nmenu_margin_y = %s\n" "$MENU_X" "$MENU_Y"
)

