#!/bin/bash
# Launch an application from a .desktop file by parsing its Exec line.
# Usage: /usr/share/Tethys/desktopFiles/launch.sh <path-to-desktop-file>

if [ -z "$1" ]; then
    echo "[Tethys] Usage: launch.sh <desktop-file>" >&2
    exit 1
fi

DESKTOP_FILE="$1"

if [ ! -f "$DESKTOP_FILE" ]; then
    echo "[Tethys] Desktop file not found: $DESKTOP_FILE" >&2
    exit 1
fi

# Extract the Exec= line
EXEC_LINE=$(grep "^Exec=" "$DESKTOP_FILE" | head -n1 | sed 's/^Exec=//')

if [ -z "$EXEC_LINE" ]; then
    echo "[Tethys] No Exec= found in $DESKTOP_FILE" >&2
    exit 1
fi

echo "[Tethys] Launching: $EXEC_LINE"
eval "$EXEC_LINE"
