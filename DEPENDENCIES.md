# Dependencies

If your Linux distribution's package manager is not supported automatically by `install.sh`, install the following packages manually using your system's package manager.

## Core Window Manager & Bar
* **`i3` (`i3-wm`)** — Tiling window manager
* **`i3blocks`** — Status bar generator for `i3bar`
* **`xfonts-terminus`** (`terminus-font` on Arch / `terminus-fonts` + `terminus-fonts-legacy-x11` on Fedora) — Bitmap font used for the top panel
* **`curl`** — Used by `i3blocks` modules (such as Weather) to fetch live data

## Launchers, Menus & Compositor
* **`rofi`** — Application launcher, clipboard history menu, wallpaper grid, Wi-Fi password prompt, and graphical `sudo` helper
* **`jgmenu`** — Cursor-anchored Control Center and panel popups
* **`picom`** — X11 compositor for transparency, fading, and blur
* **`dunst`** — Lightweight notification daemon (`notify-send` & `dunstctl`)
* **`feh`** — Wallpaper setter

## Terminal, File Manager & System Monitor
* **`kitty`** — GPU-accelerated terminal emulator
* **`nemo`** — File manager
* **`btop`** — Resource and process monitor

## Screenshots, Screen Recording & Clipboard
* **`flameshot`** — Interactive screenshot and annotation tool
* **`maim`** & **`slop`** — Command-line screenshot and region selection utilities
* **`ffmpeg`** (`ffmpeg-free` on Fedora; pair with `intel-media-driver` or `mesa-va-drivers` for hardware VA-API) — Instant CLI screen recording with hardware VA-API / `libx264` support
* **`simplescreenrecorder`** *(optional)*  (available via RPM Fusion Free on Fedora) — Graphical screen recording utility
* **`xclip`** — Command-line X11 clipboard interface
* **`greenclip`** (`rofi-greenclip` on Arch AUR, or static `x86_64` binary from [erebe/greenclip](https://github.com)) — Lightweight X11 clipboard history daemon integrated with `rofi`

## System Utilities & Controls
* **`xdotool`** — X11 window and input automation (used for auto-pasting `greenclip` selections)
* **`lxappearance`** — GTK theme and icon switcher
* **`pulseaudio-utils` (`libpulse` on Arch)** — Provides `pactl` for volume/mute controls and smart microphone detection
* **`pavucontrol`** — PulseAudio/PipeWire volume control GUI
* **`arandr`** — Visual XRandR display layout editor
* **`redshift`** — Display color temperature adjustment (Night Light toggle)
* **`network-manager` (`networkmanager` on Arch / `NetworkManager` on Fedora)** — Provides `nmcli` for the `jgmenu` Wi-Fi & wired network menu
* **`network-manager-gnome`** (`network-manager-applet` on Arch / `network-manager-applet` + `nm-connection-editor` on Fedora) — System tray network applet (`nm-applet`) and connection editor
* **`playerctl`** — Media player controller and MPRIS metadata/auto-pause integration
* **`brightnessctl`** — Backlight and screen brightness control
* **`bluez`** (`bluez` + `bluez-utils` on Arch) — Official Linux Bluetooth protocol stack and `bluetoothctl` CLI for the lightweight Bluetooth menu
* **`libnotify-bin` (`libnotify`)** — Desktop notification sender (`notify-send`) for battery alerts, media popups, and recording notifications
* **`xdg-utils`** — Desktop integration utilities (`xdg-mime`, `xdg-open`) for default file manager and link handling
* **`x11-xserver-utils` (`xorg-xrandr` / `xrandr`)** — X11 display resolution and multi-monitor configuration utility

## Python & WebKit (Welcome Hub, Cheatsheet & Optional `--with-mint-lock`)
* **`python3`** — Python 3 runtime (also used by the live `i3blocks` bar module editor)
* **`python3-gi` (`python-gobject`)** — GObject Introspection bindings for GTK
* **`gir1.2-gtk-3.0`** (`gtk3` on Arch / Fedora) — GTK 3 toolkit bindings
* **`gir1.2-webkit2-4.1`, `gir1.2-notify-0.7`** (`webkit2gtk-4.1` on Arch / `webkit2gtk4.1` on Fedora) — WebKitGTK and libnotify bindings used by the First-Boot Welcome Hub, interactive cheatsheet, `mint-lock`, and clickable action notifications
* **`python3-xlib`** (`python-xlib` on Arch / `python3-xlib` on Fedora) — X11 protocol bindings used by `mint-lock`'s lock screen supervisor
* **`python3-pam`** (`python-pam` on Arch / `pip install python-pam` on Fedora) — PAM authentication bindings used by `mint-lock` to verify passwords and fingerprints

## Optional: SDDM + Pixie Login Theme (`--with-sddm-pixie` / `--all`)
* **`sddm`** & **`git`** — Display manager and theme repository fetcher
* **Qt6 QML Modules (Modern Distros):** `qml6-module-qtquick-controls`, `qml6-module-qtquick-layouts`, `qml6-module-qtquick-effects`, `qml6-module-qt5compat-graphicaleffects`, `libqt6svg6` (Debian/Ubuntu) · `qt6-svg`, `qt6-declarative`, `qt6-5compat` (Arch/Fedora)
* **Qt5 QML Modules (Ubuntu 22.04/24.04, Debian 12, Linux Mint LTS):** `qml-module-qtgraphicaleffects`, `qml-module-qtquick-controls2`, `libqt5svg5`
