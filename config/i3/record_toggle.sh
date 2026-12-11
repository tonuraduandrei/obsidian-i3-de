#!/usr/bin/env bash
set -euo pipefail

# Standard XDG paths (matches i3blocks exactly)
OUTDIR="${XDG_VIDEOS_DIR:-$HOME/Videos}"
PIDFILE="${XDG_RUNTIME_DIR:-/tmp}/x11_ffmpeg_rec.pid"
DISPLAY_ID="${DISPLAY:-:0.0}"

notify() {
    command -v notify-send >/dev/null 2>&1 && notify-send "Screen Recorder" "$1" -i "$2" || true
}

notify_saved() {
    command -v notify-send >/dev/null 2>&1 || return 0
    nohup bash -c '
        ACTION=$(notify-send -w -t 8000 -i "camera-video" \
            --action="default=Open Videos" \
            "Screen Recorder" "Saved recording to $1 (Click to open)" 2>/dev/null || true)
        if [ -n "$ACTION" ]; then
            setsid -f xdg-open "$1" >/dev/null 2>&1
        fi
    ' _ "$OUTDIR" >/dev/null 2>&1 &
}


signal_bar() {
    # Matches signal=11 in i3blocks
    pkill -RTMIN+11 i3blocks 2>/dev/null || true
    pkill -RTMIN+11 dwmblocks 2>/dev/null || true
}

get_resolution() {
    if command -v xrandr >/dev/null 2>&1; then
        xrandr --current | awk '/\*/ {print $1; exit}'
    elif command -v xdpyinfo >/dev/null 2>&1; then
        xdpyinfo | awk '/dimensions:/ {print $2; exit}'
    else
        echo "1920x1080"
    fi
}

# Stop active recording if running
if [ -f "$PIDFILE" ]; then
    PID=$(cat "$PIDFILE")
    if kill -0 "$PID" 2>/dev/null; then
        kill -INT "$PID"
        while kill -0 "$PID" 2>/dev/null; do
            sleep 0.1
        done
        rm -f "$PIDFILE"
        signal_bar
        notify_saved
        exit 0
    else
        rm -f "$PIDFILE"
    fi
fi

# Verify ffmpeg exists
if ! command -v ffmpeg >/dev/null 2>&1; then
    notify "Error: ffmpeg is not installed" "dialog-error"
    exit 1
fi

mkdir -p "$OUTDIR"
RES=$(get_resolution)
OUT="$OUTDIR/Screencast_$(date +'%Y-%m-%d_%H-%M-%S').mp4"

# Auto-detect VA-API GPU device, otherwise fall back to CPU x264
RENDER_DEV=$(find /dev/dri -name 'renderD*' 2>/dev/null | sort | head -n 1 || true)

if [ -n "$RENDER_DEV" ] && ffmpeg -hide_banner -encoders 2>/dev/null | grep -q "h264_vaapi"; then
    ffmpeg -y -loglevel error \
        -vaapi_device "$RENDER_DEV" \
        -video_size "$RES" -framerate 30 \
        -f x11grab -draw_mouse 1 -i "$DISPLAY_ID" \
        -vf 'format=nv12,hwupload' \
        -c:v h264_vaapi -qp 22 \
        -an "$OUT" >/dev/null 2>&1 &
else
    ffmpeg -y -loglevel error \
        -video_size "$RES" -framerate 30 \
        -f x11grab -draw_mouse 1 -i "$DISPLAY_ID" \
        -c:v libx264 -preset ultrafast -crf 22 -pix_fmt yuv420p \
        -an "$OUT" >/dev/null 2>&1 &
fi

echo $! > "$PIDFILE"
signal_bar
notify "Recording started ($RES) — Ctrl+Alt+Shift+R to stop" "media-record"

