#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Syncing live configs from ~/.config into $REPO_DIR/config..."

# 1. Standard folders (direct safe sync)
for app in dunst fastfetch gtk-3.0 i3blocks jgmenu kitty rofi; do
    if [ -d "$HOME/.config/$app" ] && [ -d "$REPO_DIR/config/$app" ]; then
        cp -ru "$HOME/.config/$app/"* "$REPO_DIR/config/$app/"
    fi
done

# 2. i3 (exclude runtime current_wallpaper symlink)
if [ -d "$HOME/.config/i3" ]; then
    rsync -a --exclude='current_wallpaper' "$HOME/.config/i3/" "$REPO_DIR/config/i3/" 2>/dev/null || \
        cp "$HOME/.config/i3/config" "$REPO_DIR/config/i3/config"
fi

# 3. btop (exclude runtime btop.log)
if [ -d "$HOME/.config/btop" ]; then
    mkdir -p "$REPO_DIR/config/btop/themes"
    cp -u "$HOME/.config/btop/btop.conf" "$REPO_DIR/config/btop/" 2>/dev/null || true
    cp -ru "$HOME/.config/btop/themes/"* "$REPO_DIR/config/btop/themes/" 2>/dev/null || true
fi

# 4. copyq (exclude clipboard history .dat and .bak files)
if [ -d "$HOME/.config/copyq" ]; then
    mkdir -p "$REPO_DIR/config/copyq/themes"
    cp -u "$HOME/.config/copyq/copyq.conf" "$REPO_DIR/config/copyq/" 2>/dev/null || true
    cp -ru "$HOME/.config/copyq/themes/"* "$REPO_DIR/config/copyq/themes/" 2>/dev/null || true
fi

echo "==> All 10 config folders synced cleanly!"
echo "==> Run 'git status' and 'git diff' in $REPO_DIR to review before pushing."
