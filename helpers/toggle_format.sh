#!/bin/bash
##################################################
# Toggle monitor bit depth (8 or 10)             #
# Usage: toggle_bitdepth <monitor> <8|10>        #
##################################################

MONITOR="$1"
DEPTH="$2"

if [[ -z "$MONITOR" || -z "$DEPTH" ]]; then
    echo "Usage: toggle_bitdepth <monitor> <8|10>"
    exit 1
fi

if [[ "$DEPTH" != "8" && "$DEPTH" != "10" ]]; then
    echo "Invalid bit depth: $DEPTH (use 8 or 10)"
    exit 1
fi

# Get current monitor info via jq
json=$(hyprctl monitors -j)
scale=$(echo "$json" | jq -r --arg m "$MONITOR" '[.[] | select(.name == $m)] | .[0].scale')
width=$(echo "$json" | jq -r --arg m "$MONITOR" '[.[] | select(.name == $m)] | .[0].width')
height=$(echo "$json" | jq -r --arg m "$MONITOR" '[.[] | select(.name == $m)] | .[0].height')

if [[ "$scale" == "null" ]]; then
    echo "Monitor $MONITOR not found"
    exit 1
fi

# Use availableModes[0] for a valid mode string (e.g. "1920x1200@60.00Hz")
mode=$(echo "$json" | jq -r --arg m "$MONITOR" '[.[] | select(.name == $m)] | .[0].availableModes[0]')

# Apply via hl.monitor Lua dispatcher with new bitdepth
hyprctl eval "return hl.monitor({ output = '$MONITOR', mode = '$mode', position = 'auto', scale = $scale, bitdepth = $DEPTH })"

echo "Set $MONITOR bitdepth to $DEPTH"
