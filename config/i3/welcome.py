#!/usr/bin/env python3
import json
import os
import subprocess
import sys
import gi

gi.require_version("Gtk", "3.0")
gi.require_version("WebKit2", "4.1")
from gi.repository import Gtk, WebKit2, Gdk

STATE_DIR = os.path.expanduser("~/.config/obsidian-i3-de")
STATE_FILE = os.path.join(STATE_DIR, "welcome.json")
HOME = os.path.expanduser("~")

ACTIONS = {
    "cheatsheet": [f"{HOME}/.config/i3/cheatsheet.sh"],
    "settings": [f"{HOME}/.config/jgmenu/scripts/settings.sh", "--open"],
    "barblocks": [f"{HOME}/.config/jgmenu/scripts/barblocks.sh"],
    "wallpapers": [f"{HOME}/.config/rofi/scripts/wallpaper.sh"],
    "appearance": ["lxappearance"],
    "displays": ["arandr"],
    "recorder": ["simplescreenrecorder"],
    "launcher": ["rofi", "-show", "drun"],
}


def load_show_on_startup() -> bool:
    try:
        with open(STATE_FILE, "r") as f:
            return bool(json.load(f).get("show_on_startup", True))
    except Exception:
        return True


def save_show_on_startup(enabled: bool) -> None:
    os.makedirs(STATE_DIR, exist_ok=True)
    with open(STATE_FILE, "w") as f:
        json.dump({"show_on_startup": enabled}, f, indent=2)


def run_detached(cmd: list[str]) -> None:
    subprocess.Popen(
        cmd,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        start_new_session=True,
    )


HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
  :root {
    --bg: #080510;
    --card: #110B1F;
    --card-hover: #1A1130;
    --border: #5A3D7A;
    --accent: #9D4EDD;
    --accent-bright: #C77DFF;
    --text: #E0E0E0;
    --muted: #9D7BB8;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; user-select: none; }
  body {
    background: var(--bg);
    color: var(--text);
    font-family: system-ui, -apple-system, sans-serif;
    padding: 24px 28px;
    display: flex;
    flex-direction: column;
    height: 100vh;
    justify-content: space-between;
    border: 2px solid var(--accent);
  }
  header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-bottom: 1px solid var(--border);
    padding-bottom: 14px;
  }
  h1 { font-size: 20px; font-weight: 700; color: var(--accent-bright); letter-spacing: 0.5px; }
  .subtitle { font-size: 13px; color: var(--muted); margin-top: 4px; }
  .badge {
    background: var(--card);
    border: 1px solid var(--accent);
    color: var(--accent-bright);
    font-size: 11px;
    padding: 4px 10px;
    font-family: monospace;
  }
  .tips {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 10px;
    margin: 16px 0;
  }
  .tip {
    background: var(--card);
    border: 1px solid var(--border);
    padding: 12px;
  }
  .tip-title { font-size: 12px; font-weight: 700; color: var(--accent-bright); margin-bottom: 4px; }
  .tip-desc { font-size: 12px; color: var(--text); line-height: 1.4; }
  kbd {
    background: #1E1336;
    border: 1px solid var(--accent);
    color: var(--accent-bright);
    padding: 1px 5px;
    font-family: monospace;
    font-size: 11px;
  }
  .section-label {
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: 1px;
    color: var(--muted);
    margin-bottom: 8px;
  }
  .grid {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 10px;
  }
  button.card-btn {
    background: var(--card);
    border: 1px solid var(--border);
    color: var(--text);
    padding: 12px 10px;
    text-align: left;
    cursor: pointer;
    transition: all 0.12s ease;
  }
  button.card-btn:hover {
    background: var(--card-hover);
    border-color: var(--accent-bright);
  }
  .btn-title { display: block; font-size: 13px; font-weight: 600; color: var(--accent-bright); }
  .btn-sub { display: block; font-size: 11px; color: var(--muted); margin-top: 3px; }
  footer {
    display: flex;
    justify-content: space-between;
    align-items: center;
    border-top: 1px solid var(--border);
    padding-top: 12px;
    margin-top: 14px;
    font-size: 12px;
  }
  label.toggle { display: flex; align-items: center; gap: 8px; color: var(--muted); cursor: pointer; }
  input[type="checkbox"] { accent-color: var(--accent); width: 15px; height: 15px; cursor: pointer; }
  button.close-btn {
    background: var(--accent);
    color: #080510;
    border: none;
    padding: 7px 18px;
    font-weight: 700;
    font-size: 12px;
    cursor: pointer;
  }
  button.close-btn:hover { background: var(--accent-bright); }
</style>
</head>
<body>
  <div>
    <header>
      <div>
        <h1>OBSIDIAN i3 DESKTOP</h1>
        <div class="subtitle">Mouse-friendly when you want it. Keyboard-driven when you're ready.</div>
      </div>
      <span class="badge">X11 • i3wm</span>
    </header>

    <div class="tips">
      <div class="tip">
        <div class="tip-title">Launch Anything</div>
        <div class="tip-desc">Press <kbd>Super</kbd> + <kbd>R</kbd> to search apps, or click the bar menus at the top.</div>
      </div>
      <div class="tip">
        <div class="tip-title">Control Your Bar</div>
        <div class="tip-desc">Click <kbd>[?]</kbd> for live keybinds, or <kbd>[⚙]</kbd> to customize themes, displays &amp; modules.</div>
      </div>
      <div class="tip">
        <div class="tip-title">Capture Screen</div>
        <div class="tip-desc">Press <kbd>Ctrl+Alt+Shift+R</kbd> for instant recording, or launch SimpleScreenRecorder below.</div>
      </div>
    </div>

    <div class="section-label">Quick Launch &amp; Setup</div>
    <div class="grid">
      <button class="card-btn" onclick="send('cheatsheet')">
        <span class="btn-title">[?] Keybinds</span>
        <span class="btn-sub">Search &amp; run shortcuts</span>
      </button>
      <button class="card-btn" onclick="send('settings')">
        <span class="btn-title">[⚙] Settings</span>
        <span class="btn-sub">Quick system menu</span>
      </button>
      <button class="card-btn" onclick="send('barblocks')">
        <span class="btn-title">[≡] Bar Modules</span>
        <span class="btn-sub">Show, hide &amp; reorder</span>
      </button>
      <button class="card-btn" onclick="send('wallpapers')">
        <span class="btn-title">[W] Wallpapers</span>
        <span class="btn-sub">Switch desktop art</span>
      </button>
      <button class="card-btn" onclick="send('appearance')">
        <span class="btn-title">[A] Appearance</span>
        <span class="btn-sub">GTK themes &amp; icons</span>
      </button>
      <button class="card-btn" onclick="send('displays')">
        <span class="btn-title">[D] Displays</span>
        <span class="btn-sub">Arrange monitors</span>
      </button>
      <button class="card-btn" onclick="send('recorder')">
        <span class="btn-title">[●] Recorder GUI</span>
        <span class="btn-sub">SimpleScreenRecorder</span>
      </button>
      <button class="card-btn" onclick="send('launcher')">
        <span class="btn-title">[>] App Menu</span>
        <span class="btn-sub">Browse all apps</span>
      </button>
    </div>
  </div>

  <footer>
    <label class="toggle">
      <input type="checkbox" id="startup" __CHECKED__ onchange="toggleStartup(this.checked)">
      Show this welcome screen on startup
    </label>
    <button class="close-btn" onclick="send('close')">Get Started (Esc)</button>
  </footer>

<script>
  function send(action) {
    window.webkit.messageHandlers.obsidian.postMessage(action);
  }
  function toggleStartup(val) {
    window.webkit.messageHandlers.obsidian.postMessage("startup:" + (val ? "1" : "0"));
  }
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") send("close");
  });
</script>
</body>
</html>
"""


class WelcomeWindow(Gtk.Window):
    def __init__(self, show_on_startup: bool):
        super().__init__(title="Obsidian i3 Welcome")
        self.set_default_size(760, 460)
        self.set_resizable(False)
        self.set_position(Gtk.WindowPosition.CENTER)

        rgba = Gdk.RGBA()
        rgba.parse("#080510")
        self.override_background_color(Gtk.StateFlags.NORMAL, rgba)

        manager = WebKit2.UserContentManager()
        manager.register_script_message_handler("obsidian")
        manager.connect("script-message-received::obsidian", self.on_message)

        webview = WebKit2.WebView.new_with_user_content_manager(manager)
        settings = webview.get_settings()
        settings.set_enable_developer_extras(False)

        html = HTML_TEMPLATE.replace("__CHECKED__", "checked" if show_on_startup else "")
        webview.load_html(html, "file:///")

        self.add(webview)
        self.connect("destroy", Gtk.main_quit)

    def on_message(self, _manager, message):
        payload = message.get_js_value().to_string()
        if payload == "close":
            Gtk.main_quit()
        elif payload.startswith("startup:"):
            save_show_on_startup(payload.endswith(":1"))
        elif payload in ACTIONS:
            run_detached(ACTIONS[payload])


def main():
    force = "--force" in sys.argv
    show_on_startup = load_show_on_startup()
    if not force and not show_on_startup:
        return
    win = WelcomeWindow(show_on_startup)
    win.show_all()
    Gtk.main()


if __name__ == "__main__":
    main()

