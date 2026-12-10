# Obsidian i3 DE

A cohesive, lightweight, **distro-agnostic**, desktop-environment-style **i3-wm** setup built around an **AMOLED black (`#080510`)** and **neon purple (`#9D4EDD` / `#C77DFF`)** aesthetic—complete with interactive `i3blocks` popups, a `jgmenu` Control Center, an auto-generated `Super + ?` keybindings cheatsheet, and a custom WebView lockscreen (`mint-lock`).

## Screenshots

| Desktop Overview (`fastfetch` + `btop`) | Rofi Wallpaper Switcher |
| :---: | :---: |
| ![Desktop Overview](screenshots/desktop.png) | ![Rofi Wallpaper Switcher](screenshots/wallpaper-menu.png) |

## Supported Distros & Dependencies

* **Automated Installation:** Supported natively across Debian/Ubuntu (`apt`), Arch Linux (`pacman`), and Fedora (`dnf`) via `install.sh`.
* **Manual / Universal Fallback:** Compatible with any X11 Linux distribution—see **[DEPENDENCIES.md](DEPENDENCIES.md)** for the full list of required packages.

## Highlights

* **Smoked-Glass Top Panel (`i3bar` + `i3blocks`):** Interactive modules for Wi-Fi, Weather, Audio, Screen Recording, Battery, System Stats, Power, and a `⚙` Settings popup.
* **Interactive Battery & Charge Limit Module:** Displays an ASCII charge bar, percentage, and active charge cap (`(80)`). **Left-click** opens the `jgmenu` power profile selector; **right-click** toggles `/sys/class/power_supply/BAT0/charge_control_end_threshold` between `80%` and `100%` passwordlessly (configured automatically via `systemd-tmpfiles` in `install.sh`, and silently skipped on hardware without charge threshold support).
* **`jgmenu` Control Center:** Cursor-anchored menus for Appearance (`lxappearance`), Displays (`arandr`), Audio (`pavucontrol`), Network (`nm-connection-editor`), Lockscreen Themes, and a dynamic **Wallpaper Switcher** (`rofi` visual grid scanning `~/Pictures`).
* **Distro-Agnostic System Maintenance & `rofi` Sudo Helper:** Includes a `[M] Maintenance` submenu inside `⚙` Settings with one-click **Update All** (`apt`, `pacman`/`yay`/`paru`, `dnf`, `zypper`, `flatpak`, and `pipx` inside a floating `kitty` window) and **Deep Clean** (cache, logs, crash reports, and Trash purge)—authenticated natively via a lightweight, zero-dependency `rofi` password prompt (`~/.config/rofi/scripts/sudo.sh`) with no external Polkit agent required.
* **Smart Reboot Indicator (`[PWR (!)]`):** Automatically detects pending kernel or core library updates across Debian/Ubuntu/Mint (`/var/run/reboot-required`), Fedora (`dnf needs-restarting`), and Arch (`/usr/lib/modules`), highlighting `[PWR]` as `[PWR (!)]` and adding a `[!] REBOOT REQUIRED` banner inside the `jgmenu` Power Menu.
* **Lightweight `bluez` Bluetooth Menu:** Pure `bluetoothctl`-powered `jgmenu` controls for toggling radio power, scanning, pairing, and viewing connected device battery levels (`Experimental = true`), configured with `AutoEnable=false` to conserve battery at boot.
* **Live Keybindings Cheatsheet (`Super + ?`):** Automatically parses `~/.config/i3/config` into a searchable floating overlay.
* **Custom WebView Lockscreen (`mint-lock`):** Includes multiple built-in lockscreen themes (`aurora`, `constellation`, `phosphor`, `terminal`, `orbit`, and more) plus a visual theme explorer (`Super + Alt + L`).
* **Unified AMOLED + Dracula Styling:** Ships with `Adwaita-AMOLED`, `Dracula` icons, a custom neon-purple GTK3 accent overlay, and matching `kitty`, `rofi`, `dunst`, `btop`, and `copyq` (Pure Purple & Neon Magenta) configs.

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
| `Print` / `Shift + Print` | Interactive / Fullscreen Screenshot (`flameshot` / `maim`) |
| `Ctrl + Alt + Shift + R` | Toggle Screen Recording |
| `Super + H/J/K/L` or Arrows | Focus Window |
| `Super + Shift + H/J/K/L` | Move Window |
| `Super + 1..5` / `Ctrl + F1..F4` | Switch Workspace |
| `Super + Shift + R` | Restart i3 in-place |
