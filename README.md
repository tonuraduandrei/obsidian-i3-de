# Obsidian i3 DE

A cohesive, lightweight, **distro-agnostic**, desktop-environment-style **i3-wm** setup built around an **AMOLED black (`#080510`)** and **neon purple (`#9D4EDD` / `#C77DFF`)** aesthetic—designed to be **mouse-friendly for newcomers** and **keyboard-driven for power users**. Complete with interactive `i3blocks` popups, a `jgmenu` Control Center, a First-Boot Welcome & Quick-Start app, an auto-generated `Super + ?` keybindings cheatsheet, and a custom WebView lockscreen [`mint-lock`](https://github.com/PhillipMwaniki/mint-lock.git).

## Video Demos

### First-Boot Experience & Control Center
![First-Boot Experience & Control Center](screenshots/FirstBoot.gif)

### Interactive Bar Modules & Keyboard Shortcuts (`screenkey` showcase)
![Interactive Bar Modules & Keyboard Shortcuts](screenshots/Shortcuts.gif)

## Screenshots

| Desktop Overview (`fastfetch` + `btop`) | Rofi Wallpaper Switcher |
| :---: | :---: |
| ![Desktop Overview](screenshots/desktop.png) | ![Rofi Wallpaper Switcher](screenshots/wallpaper-menu.png) |

## Supported Distros & Dependencies

* **Automated Installation:** Supported natively across Debian/Ubuntu/Mint (`apt`), Arch Linux (`pacman`), and Fedora (`dnf`) via `install.sh`.
* **Manual / Universal Fallback:** Compatible with any X11 Linux distribution—see **[DEPENDENCIES.md](DEPENDENCIES.md)** for the full list of required packages.

## System Requirements & Resource Footprint

Obsidian i3 DE delivers a full desktop-environment workflow while staying light enough for older hardware and low-RAM laptops.


| Metric | Full Suite (Default) | Notes |
| :--- | :--- | :--- |
| **Idle RAM Usage** | **~350–400 MB** | Measured at cold boot with `picom`, `greenclip`, `i3blocks`, and `dunst` active |
| **Minimum RAM** | **2 GB** | 4 GB+ recommended for modern web browsing |
| **Verified Disk Footprint (Default)** | **102.92 MiB (`107,924,394` bytes)** | Exact byte-for-byte total across all 34 APT packages, VA-API drivers, `nemo`, `greenclip`, `mint-lock`, themes, icons, and configs |
| **Verified Disk Footprint (`--with-sddm-pixie`)** | **122.87 MiB (`128,839,933` bytes)** | Adds SDDM, Qt QML modules (`8,795,136` bytes), and the Pixie login theme (`12,120,403` bytes) |
| **Architecture** | **x86_64 / ARM64** | Compatible with any X11 Linux distribution |

## Highlights

* **First-Boot Welcome & Quick-Start Hub (`welcome.py`):** Automatically greets new users on first login with a styled WebKit2 onboarding window featuring one-click launchers (Keybinds, Settings, Bar Modules, Wallpapers, Displays, Appearance, and Screen Recorder) plus a persistent *"Show this welcome screen on startup"* toggle.
* **Smoked-Glass Top Panel (`i3bar` + `i3blocks`):** Interactive modules for Wi-Fi, Weather, Audio, Screen Recording, Battery, System Stats, Power, `[?]` Live Keybinds, and a `[⚙]` Settings popup (**left-click `[⚙]`** for the Control Center; **right-click `[⚙]`** to show, hide, or reorder bar modules live).
* **Dual Screen Recording (CLI VA-API + GUI):**
  * **Keyboard / Instant (`Ctrl + Alt + Shift + R`):** Zero-bloat `ffmpeg` capture with automatic multi-monitor geometry detection, hardware VA-API probing (with `libx264` fallback), a live `● REC 00:00` timer in `i3blocks` (left-click to stop, right-click to open `~/Videos`), and clickable `dunst` notifications that open `~/Videos` directly in Nemo.
  * **Beginner GUI (`SimpleScreenRecorder`):** Included out of the box for users who prefer a visual capture and audio-routing wizard.
* **Interactive Battery & Smart Charge Alerts:** Displays an ASCII charge bar, percentage, active charge cap (`(80)`), and one-shot `dunst` notifications when battery drops to critical (`<= 15%`) or reaches your configured charge limit (`80%` / `100%`). **Left-click** opens the `jgmenu` power profile selector (with clamped `HLTH` & live wattage); **right-click** toggles `/sys/class/power_supply/BAT0/charge_control_end_threshold` between `80%` and `100%` passwordlessly via `systemd-tmpfiles`.
* **`jgmenu` Control Center:** Cursor-anchored menus for Welcome & Help, Appearance (`lxappearance`), Displays (`arandr`), Audio (`pavucontrol`), Network (`nm-connection-editor`), Lockscreen Themes, live Bar Module management, and a dynamic **Wallpaper Switcher** (`rofi` visual grid scanning `~/Pictures`).
* **Distro-Agnostic System Maintenance & `rofi` Sudo Helper:** Includes a `[M] Maintenance` submenu inside `[⚙]` Settings with one-click **Update All** (`apt`, `pacman`/`yay`/`paru`, `dnf`, `zypper`, `flatpak`, and `pipx` inside a floating `kitty` window) and **Deep Clean** (cache, logs, crash reports, and Trash purge)—authenticated natively via a lightweight `rofi` password prompt (`~/.config/rofi/scripts/sudo.sh`) with no external Polkit agent required.
* **Smart Reboot Indicator (`[PWR (!)]`):** Automatically detects pending kernel or core library updates across Debian/Ubuntu/Mint (`/var/run/reboot-required`), Fedora (`dnf needs-restarting`), and Arch (`/usr/lib/modules`), highlighting `[PWR]` as `[PWR (!)]` and adding a `[!] REBOOT REQUIRED` banner inside the `jgmenu` Power Menu.
* **Lightweight `bluez` & `nmcli` Network Menus:** Pure `bluetoothctl` and `nmcli`-powered `jgmenu` popups with device grouping (`Connected` / `Paired` / `Discovered`), connected Bluetooth battery levels (`Experimental = true`), `[-] Forget` submenus for unpairing/deleting saved networks, and a themed `rofi` Wi-Fi password prompt.
* **Smart MPRIS Media & Audio Control Center:** Dynamically prepends a live `[||]` / `[>]` playback indicator to the ASCII volume module when any MPRIS-compatible app (`ytm-player`, Zen/Firefox, Spotify, MPV, VLC) is active, **automatically pauses background music** when a new media source starts playing (resuming it when the new source stops), and opens a compact `jgmenu` popup on **left-click** for track info (with clean, empty-field-aware `dunst` popups), playback controls, live mute indicators, smart headset/external microphone targeting, and `pavucontrol`.
* **Live Keybindings Cheatsheet (`Super + ?` or `[?]` in Bar):** Automatically parses `~/.config/i3/config` into a searchable floating overlay—press **Enter** on any entry to run the command immediately.
* **Custom WebView Lockscreen (`mint-lock`):** Features multiple built-in themes (`aurora`, `constellation`, `phosphor`, `terminal`, `orbit`, and more) and a visual theme explorer (`Super + Alt + L`).
* **Unified AMOLED + Dracula Styling:** Ships with `Adwaita-AMOLED`, `Dracula` icons, a custom neon-purple GTK3 accent overlay, and matching `kitty`, `rofi` (including `greenclip` clipboard menu), `dunst`, and `btop` configs.

## Installation
> **X11 Edition (i3-wm)** • Prefer Wayland? Check out my SwayFX desktop environment at **[tonuraduandrei/Obsidian-Sway-DE](https://github.com/tonuraduandrei/Obsidian-Sway-DE)**

### Quick One-Line Install
```bash
git clone --depth 1 https://github.com/tonuraduandrei/obsidian-i3-de.git /tmp/obsidian-i3-de && cd /tmp/obsidian-i3-de && ./install.sh && rm -rf /tmp/obsidian-i3-de
```

### Standard Clone & Install
```bash
git clone https://github.com/tonuraduandrei/obsidian-i3-de.git
cd obsidian-i3-de
./install.sh
```

*(Your existing `~/.config` folders are automatically backed up to `~/.config-backup-<timestamp>` before anything is copied.)*

**Optional: Install SDDM + Pixie Login Theme**
To also install SDDM with the Material You [Pixie SDDM](https://github.com/xCaptaiN09/pixie-sddm) theme (auto-selecting Qt6 or Qt5 and syncing your Obsidian wallpaper palette):

```bash
./install.sh --all              # Full install (i3 + mint-lock + SDDM Pixie)
./install.sh --with-mint-lock   # Include WebKit2 mint-lock & theme explorer
./install.sh --with-sddm-pixie  # Include SDDM + Pixie login theme
```

### Uninstallation

To cleanly remove Obsidian i3 DE, revert system-level rules, and restore your most recent `~/.config-backup-<timestamp>`:

```bash
cd obsidian-i3-de
./uninstall.sh
```

*(If you installed SDDM + Pixie and also want to switch back to your previous display manager such as LightDM or GDM, run `./uninstall.sh --all                # Full cleanup (mint-lock + SDDM Pixie)
./uninstall.sh --remove-mint-lock   # Remove mint-lock & theme explorer
./uninstall.sh --remove-sddm-pixie  # Remove Pixie SDDM theme & restore previous DM`.)*

## Essential Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Super + ?` | Open searchable Keybindings Cheatsheet (also clickable `[?]` in bar) |
| `Super + R` | App Launcher (`rofi`) |
| `Super + Enter` / `Ctrl + Alt + T` | Open Terminal (`kitty`) |
| `Super + E` | File Manager (`nemo`) |
| `Super + V` / `Menu` | Clipboard Manager (`greenclip` + `rofi`) |
| `Ctrl + Shift + Esc` | System Monitor (`btop`) |
| `Super + Ctrl + L` | Lock Screen (`mint-lock`) |
| `Super + Alt + L` | Lockscreen Theme Explorer |
| `Super + Shift + E` | Power Menu (`jgmenu`) |
| `Super + Shift + N` | Network Menu (`jgmenu`) |
| `Print` / `Shift + Print` | Interactive / Fullscreen Screenshot (`flameshot` / `maim`) |
| `Ctrl + Alt + Shift + R` | Toggle Screen Recording (`ffmpeg` VA-API / `x264`) |
| `Super + H/J/K/L` or Arrows | Focus Window |
| `Super + Shift + H/J/K/L` | Move Window |
| `Super + 1..5` / `Ctrl + F1..F4` | Switch Workspace |
| `Super + Shift + R` | Restart i3 in-place |

## Credits & Acknowledgements
* **[mint-lock](https://github.com/PhillipMwaniki/mint-lock)** by [Phillip Mwaniki](https://github.com/PhillipMwaniki) — Original X11 WebView lockscreen and theme explorer, adapted here for distro-agnostic `i3-wm` setups (MIT License).
* **[pixie-sddm](https://github.com/xCaptaiN09/pixie-sddm)** by [xCaptaiN09](https://github.com/xCaptaiN09) — Material Design 3 Qt6/Qt5 SDDM theme optionally deployed via `--with-sddm-pixie`.
* **[greenclip](https://github.com)** by [erebe](https://github.com) — Lightweight, static-binary X11 clipboard manager integrated with `rofi`.
