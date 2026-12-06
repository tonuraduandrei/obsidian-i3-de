#!/usr/bin/env bash
PIDFILE="/tmp/i3_ffmpeg_rec.pid"

if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    # Stop active recording gracefully so MP4 finalizes cleanly
    kill -INT "$(cat "$PIDFILE")"
    rm -f "$PIDFILE"
    pkill -RTMIN+11 i3blocks
    notify-send "Screen Recorder" "Saved recording to ~/Videos" -i camera-video
else
    mkdir -p ~/Videos
    OUT="$HOME/Videos/Screencast_$(date +'%Y-%m-%d_%H-%M-%S').mp4"
    ffmpeg -y -video_size 1920x1080 -framerate 30 -f x11grab -i :0.0 -c:v libx264 -preset ultrafast -crf 22 -pix_fmt yuv420p "$OUT" >/dev/null 2>&1 &
    echo $! > "$PIDFILE"
    pkill -RTMIN+11 i3blocks
    notify-send "Screen Recorder" "Recording started (Ctrl+Alt+Shift+R to stop)" -i media-record
fi

