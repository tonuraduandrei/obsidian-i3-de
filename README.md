# Obsidian i3 DE

A cohesive, lightweight, desktop-environment-style **i3-wm** setup built around an **AMOLED black (`#080510`)** and **neon purple (`#9D4EDD` / `#C77DFF`)** aesthetic—complete with interactive `i3blocks` popups, a `jgmenu` Control Center, an auto-generated `Super + ?` keybindings cheatsheet, and a custom WebView lockscreen (`mint-lock`).

## Screenshots

| Desktop Overview (`fastfetch` + `btop`) | Rofi Wallpaper Switcher |
| :---: | :---: |
| ![Desktop Overview](screenshots/desktop.png) | ![Rofi Wallpaper Switcher](screenshots/wallpaper-menu.png) |

## Highlights

* **Smoked-Glass Top Panel (`i3bar` + `i3blocks`):** Interactive modules for Wi-Fi, Weather, Audio, Screen Recording, System Stats, Power, and a `⚙` Settings popup.
* **`jgmenu` Control Center:** Cursor-anchored menus for Appearance (`lxappearance`), Displays (`arandr`), Audio (`pavucontrol`), Network (`nm-connection-editor`), Lockscreen Themes, and a dynamic **Wallpaper Switcher** (`rofi` visual grid scanning `~/Pictures`).
* **Live Keybindings Cheatsheet (`Super + ?`):** Automatically parses `~/.config/i3/config` into a searchable floating overlay.
* **Custom WebView Lockscreen (`mint-lock`):** Includes multiple built-in lockscreen themes (`aurora`, `constellation`, `phosphor`, `terminal`, `orbit`, and more) plus a visual theme explorer (`Super + Alt + L`).
* **Unified AMOLED + Dracula Styling:** Ships with `Adwaita-AMOLED`, `Dracula` icons, a custom neon-purple GTK3 accent overlay, and matching `kitty`, `rofi`, `dunst`, `btop`, and `copyq` configs.

*(P.S. the `(80)` in the battery module is `/sys/class/power_supply/BAT0/charge_control_end_threshold`.)*

## Installation

```bash
git clone https://github.com/tonuraduandrei/obsidian-i3-de.git
cd obsidian-i3-de
./install.sh
```

*(Your existing `~/.config` folders are automatically backed up to `~/.config-backup-<timestamp>` before anything is copied.)*

## Essential Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Super + ?` | Open searchable Keybindings Cheatsheet |
| `Super + R` | App Launcher (`rofi`) |
| `Super + Enter` / `Ctrl + Alt + T` | Open Terminal (`kitty`) |
| `Super + E` | File Manager (`nemo`) |
| `Super + V` | Clipboard Manager (`copyq`) |
| `Ctrl + Shift + Esc` | System Monitor (`btop`) |
| `Super + Ctrl + L` | Lock Screen (`mint-lock`) |
| `Super + Alt + L` | Lockscreen Theme Explorer |
| `Super + Shift + E` | Power Menu (`jgmenu`) |
| `Print` / `Shift + Print` | Area / Fullscreen Screenshot (`maim` + clipboard) |
| `Ctrl + Alt + Shift + R` | Toggle Screen Recording |
| `Super + H/J/K/L` or Arrows | Focus Window |
| `Super + Shift + H/J/K/L` | Move Window |
| `Super + 1..5` / `Ctrl + F1..F4` | Switch Workspace |
| `Super + Shift + R` | Restart i3 in-place |

