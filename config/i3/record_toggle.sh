#!/usr/bin/env bash
set -euo pipefail

# Standard XDG paths (matches i3blocks exactly)
OUTDIR="${XDG_VIDEOS_DIR:-$HOME/Videos}"
PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/x11_ffmpeg_rec.pid"
DISPLAY_ID="${DISPLAY:-:0.0}"

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send -a "ScreenRecorder" "Screen Recorder" "$1" -i "$2" || true
}

notify_saved() {
    local FILE_PATH="$1"
    local OUT_DIR="$OUTDIR"
    setsid -f /usr/bin/python3 -c '
import sys, subprocess, gi
gi.require_version("Notify", "0.7")
from gi.repository import Notify, GLib

out_dir, filename = sys.argv[1], sys.argv[2]
loop = GLib.MainLoop()
Notify.init("ScreenRecorder")
n = Notify.Notification.new("Screen Recorder", f"Saved: {filename}\n(Click to open folder)", "camera-video")
n.set_timeout(8000)

def on_action(notif, action, *args):
    subprocess.Popen(["xdg-open", out_dir], start_new_session=True)
    loop.quit()

n.add_action("default", "Open Videos", on_action)
n.connect("closed", lambda *a: loop.quit())
n.show()
loop.run()
' "$OUT_DIR" "$(basename "$FILE_PATH")" >/dev/null 2>&1
    sleep 0.1
}

signal_bar() {
    # Matches signal=11 in i3blocks
    pkill -RTMIN+11 i3blocks 2>/dev/null || true
    pkill -RTMIN+11 dwmblocks 2>/dev/null || true
}

# Gets primary monitor geometry (WIDTHxHEIGHT and +X,Y offset) for clean multi-monitor support
get_capture_geometry() {
    if command -v xrandr >/dev/null 2>&1; then
        # Prefer primary monitor, fallback to first connected active monitor
        GEOM=$(xrandr --current | awk '/ connected primary / {print $4; exit}')
        [ -z "$GEOM" ] && GEOM=$(xrandr --current | awk '/ connected [0-9]+x[0-9]+/ {print $3; exit}')
        if [[ "$GEOM" =~ ^([0-9]+x[0-9]+)\+([0-9]+)\+([0-9]+)$ ]]; then
            echo "${BASH_REMATCH[1]} +${BASH_REMATCH[2]},${BASH_REMATCH[3]}"
            return
        fi
    fi
    if command -v xdpyinfo >/dev/null 2>&1; then
        RES=$(xdpyinfo | awk '/dimensions:/ {print $2; exit}')
        echo "${RES:-1920x1080} +0,0"
    else
        echo "1920x1080 +0,0"
    fi
}

# Stop active recording if running
if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE" 2>/dev/null || true)
    if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
        kill -INT "$PID"
        while kill -0 "$PID" 2>/dev/null; do
            sleep 0.1
        done
        LAST_OUT=$(cat "${PIDFILE}.out" 2>/dev/null || echo "$OUTDIR")
        rm -f "$PIDFILE" "${PIDFILE}.out"
        signal_bar
        notify_saved "$LAST_OUT"
        exit 0
    else
        rm -f "$PIDFILE" "${PIDFILE}.out"
    fi
fi

# Verify ffmpeg exists
if ! command -v ffmpeg >/dev/null 2>&1; then
    notify "Error: ffmpeg is not installed" "dialog-error"
    exit 1
fi

mkdir -p "$OUTDIR"
read -r RES OFFSET <<< "$(get_capture_geometry)"
OUT="$OUTDIR/Screencast_$(date +'%Y-%m-%d_%H-%M-%S').mp4"

# Probe VA-API hardware encoding with a 1-frame test (prevents silent crash on NVIDIA/VMs)
RENDER_DEV=$(find /dev/dri -name 'renderD*' 2>/dev/null | sort | head -n 1 || true)
USE_VAAPI=0
if [ -n "$RENDER_DEV" ] && ffmpeg -hide_banner -loglevel error \
    -vaapi_device "$RENDER_DEV" -f lavfi -i nullsrc=s=256x256:d=0.1 \
    -vf 'format=nv12,hwupload' -c:v h264_vaapi -frames:v 1 -f null - >/dev/null 2>&1; then
    USE_VAAPI=1
fi

if [ "$USE_VAAPI" -eq 1 ]; then
    ffmpeg -y -loglevel error \
        -vaapi_device "$RENDER_DEV" \
        -video_size "$RES" -framerate 30 \
        -f x11grab -draw_mouse 1 -i "${DISPLAY_ID}${OFFSET}" \
        -vf 'format=nv12,hwupload' \
        -c:v h264_vaapi -qp 22 \
        -an "$OUT" >/dev/null 2>&1 &
else
    ffmpeg -y -loglevel error \
        -video_size "$RES" -framerate 30 \
        -f x11grab -draw_mouse 1 -i "${DISPLAY_ID}${OFFSET}" \
        -c:v libx264 -preset ultrafast -crf 22 -pix_fmt yuv420p \
        -an "$OUT" >/dev/null 2>&1 &
fi

REC_PID=$!
sleep 0.25
if ! kill -0 "$REC_PID" 2>/dev/null; then
    notify "Error: Failed to start screen recording" "dialog-error"
    exit 1
fi

echo "$REC_PID" > "$PIDFILE"
echo "$OUT" > "${PIDFILE}.out"
signal_bar
notify "Recording started ($RES) — Ctrl+Alt+Shift+R to stop" "media-record"

