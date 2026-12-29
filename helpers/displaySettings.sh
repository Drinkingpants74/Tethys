#!/bin/bash
#####################################
# Export current Hyprland monitors  #
#         to monitors.conf          #
#####################################

CONFIG_FILE="${HOME}/.config/tethys/monitors.conf"

# Ensure the config directory exists
mkdir -p "$(dirname "${CONFIG_FILE}")"

# Get JSON output from hyprctl and parse with jq
json_output=$(hyprctl monitors -j 2>/dev/null)

# Clear the config file
> "${CONFIG_FILE}"

# Iterate over each monitor using jq
monitor_count=$(echo "$json_output" | jq 'length')

for (( idx=0; idx<monitor_count; idx++ )); do
    name=$(echo "$json_output" | jq -r ".[$idx].name")
    x=$(echo "$json_output" | jq -r ".[$idx].x")
    y=$(echo "$json_output" | jq -r ".[$idx].y")
    scale=$(echo "$json_output" | jq -r ".[$idx].scale")
    vrr=$(echo "$json_output" | jq -r ".[$idx].vrr")
    hdr=$(echo "$json_output" | jq -r ".[$idx].hardwareDetails.hdr")
    current_format=$(echo "$json_output" | jq -r ".[$idx].currentFormat")

    # HDR support: convert bool to int (1 = true, 0 = false)
    if [[ "$hdr" == "true" ]]; then
        hdr_int=1
    else
        hdr_int=0
    fi

    # Bit depth from pixel format
    case "$current_format" in
        *8888*)    bit_depth=8 ;;
        *2101010*) bit_depth=10 ;;
        *)         bit_depth=8 ;;
    esac

    # Color mode from color management preset
    color_mode=$(echo "$json_output" | jq -r ".[$idx].colorManagementPreset")

    cat >> "${CONFIG_FILE}" <<EOF
MonSTART:
${name}
${x}x${y}
${scale}
${vrr}
${hdr_int}
${color_mode}
${bit_depth}
MonEND
EOF
done

echo "Monitors written to ${CONFIG_FILE}"
