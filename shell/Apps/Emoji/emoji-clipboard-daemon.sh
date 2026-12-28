#!/bin/bash
# Persistent clipboard daemon for emoji picker
# Starts wl-paste --watch to serve clipboard content from a file
# Usage: emoji-clipboard-daemon.sh [initial-text]

DATA_DIR="$XDG_STATE_HOME/emoji-picker"
if [ -z "$XDG_STATE_HOME" ]; then
    DATA_DIR="$HOME/.local/state/emoji-picker"
fi
CLIP_FILE="$DATA_DIR/clipboard-content"
PID_FILE="$DATA_DIR/clip-daemon.pid"

mkdir -p "$DATA_DIR"

# If initial text provided, write it
if [ -n "$1" ]; then
    printf '%s' "$1" > "$CLIP_FILE"
fi

# If a daemon is already running, just update the file and exit
if [ -f "$PID_FILE" ]; then
    old_pid=$(cat "$PID_FILE")
    if kill -0 "$old_pid" 2>/dev/null; then
        printf '%s' "${1:-$(cat "$CLIP_FILE" 2>/dev/null)}" > "$CLIP_FILE"
        exit 0
    fi
fi

# Start persistent wl-paste watcher
wl-paste --watch sh -c "cat '$CLIP_FILE' | wl-copy" &
echo $! > "$PID_FILE"

# Write initial content
if [ -n "$1" ]; then
    printf '%s' "$1" > "$CLIP_FILE"
fi

echo "$!"
