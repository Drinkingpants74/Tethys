#!/bin/bash
#####################################
# Export current Hyprland monitors  #
#         to monitors.conf          #
#####################################

CONFIG_FILE="${HOME}/.config/tethys/monitors.conf"

# Ensure the config directory exists
mkdir -p "$(dirname "${CONFIG_FILE}")"

# Get raw output from hyprctl
output=$(hyprctl monitors)

# Clear the config file
> "${CONFIG_FILE}"

# Parse each monitor block
monitor_name=""
position=""
scale=""
vrr=""

while IFS= read -r line; do
    # Detect monitor header: "Monitor eDP-1 (ID 0):"
    if [[ "$line" =~ ^Monitor[[:space:]]+(.*)[[:space:]]\(ID[[:space:]]+[0-9]+\): ]]; then
        # If we already have a monitor block, write it out
        if [[ -n "$monitor_name" ]]; then
            cat >> "${CONFIG_FILE}" <<EOF
MonSTART:
${monitor_name}
${position}
${scale}
${vrr}
-1
MonEND
EOF
        fi
        monitor_name="${BASH_REMATCH[1]}"
        position=""
        scale=""
        vrr=""
    fi

    # Extract position: "1920x1200@60.00100 at 0x0" or "2560x1440@165 at 1920x0"
    if [[ "$line" =~ at[[:space:]]+(0x[0-9a-fA-F]+x[0-9a-fA-F]*|[0-9]+x[0-9]+) ]]; then
        position="${BASH_REMATCH[1]}"
    fi

    # Extract scale: "scale: 1.25"
    if [[ "$line" =~ ^[[:space:]]+scale:[[:space:]]+([0-9.]+) ]]; then
        scale="${BASH_REMATCH[1]}"
    fi

    # Extract vrr: "vrr: false"
    if [[ "$line" =~ ^[[:space:]]+vrr:[[:space:]]+(true|false) ]]; then
        vrr="${BASH_REMATCH[1]}"
    fi
done <<< "$output"

# Write the last monitor block
if [[ -n "$monitor_name" ]]; then
    cat >> "${CONFIG_FILE}" <<EOF
MonSTART:
${monitor_name}
${position}
${scale}
${vrr}
-1
MonEND
EOF
fi

echo "Monitors written to ${CONFIG_FILE}"
