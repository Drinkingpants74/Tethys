#!/bin/bash

###############################
# Load Settings into Hyprland #
###############################

settingsPath="${HOME}/.config/tethys/config.json"

if [ ! -f "${settingsPath}" ]; then
    settingsPath="/usr/share/Tethys/extras/config.json"
fi

# Ensure jq is available
if ! command -v jq &> /dev/null; then
    echo "Error: jq is required but not installed."
    exit 1
fi

json_val() {
    jq -r "$1" "$2" 2>/dev/null | sed 's/^"//;s/"$//;s/^#//'
}

# --- Read settings from config.json ---
declare blur="$(json_val '.settings.blur' "${settingsPath}")"
declare transparency="$(json_val '.settings.transparency' "${settingsPath}")"
declare borderWidth="$(json_val '.settings.borderWidth' "${settingsPath}")"
declare cornerRadius="$(json_val '.settings.cornerRadius' "${settingsPath}")"

# --- Default glassy-look visual settings (not in config.json) ---
declare shadow_enabled="true"
declare shadow_range="4"
declare shadow_render_power="3"
declare shadow_color="0xee1a1a1a"
declare decoration_rounding_power="2"
declare active_opacity="1.0"
declare inactive_opacity="1.0"
declare resize_on_border="true"
declare blur_size="3"
declare blur_passes="1"
declare blur_vibrancy="0.1696"
declare blur_ignore_opacity="false"
declare blur_variant="acrylic"

# --- Convert transparency (0-15) to opacity values ---
# transparency 0 = fully opaque (1.0), transparency 15 = fully transparent (0.0)
if [ -n "${transparency}" ] && [ "${transparency}" -ge 0 ] 2>/dev/null && [ "${transparency}" -le 15 ] 2>/dev/null; then
    opacity_val=$((15 - transparency))
    if [ "${opacity_val}" -le 0 ]; then
        active_opacity="0.1"
        inactive_opacity="0.1"
    elif [ "${opacity_val}" -ge 15 ]; then
        active_opacity="1.0"
        inactive_opacity="1.0"
    else
        active_opacity=$(echo "scale=2; ${opacity_val} / 15" | bc)
        inactive_opacity=$(echo "scale=2; ${opacity_val} / 15" | bc)
    fi
fi

# --- Apply settings to Hyprland via hl (Quickshell Hyprland API) ---
# Use a single hyprctl --batch call for performance

hyprctl --batch "
    deco { rounding = ${cornerRadius} };
    deco { rounding_power = ${decoration_rounding_power} };
    deco { active_opacity = ${active_opacity} };
    deco { inactive_opacity = ${inactive_opacity} };
    deco { shadow { enabled = ${shadow_enabled} }; };
    deco { shadow { range = ${shadow_range} }; };
    deco { shadow { render_power = ${shadow_render_power} }; };
    deco { shadow { color = ${shadow_color} }; };
    deco { blur { enabled = ${blur} }; };
    deco { blur { size = ${blur_size} }; };
    deco { blur { passes = $loadSettings.sh{blur_passes} }; };
    deco { blur { vibrancy = ${blur_vibrancy} }; };
    deco { blur { ignore_opacity = ${blur_ignore_opacity} }; };
    deco { blur { variant = ${blur_variant} }; };
    gen { gaps_in = ${gaps_in} };
    gen { gaps_out = ${gaps_out} };
    gen { border_size = ${borderWidth} };
    gen { resize_on_border = ${resize_on_border} };
"

echo "Tethys settings loaded: blur=${blur} transparency=${transparency} borderWidth=${borderWidth} cornerRadius=${cornerRadius}"
