#!/bin/bash

json_val() {
    jq -r "$1" "$2" 2>/dev/null | sed 's/^"//;s/"$//;s/^#//'
}

monitors_json=$(hyprctl monitors all -j | jq -c '[
  .[] | select(.disabled == false) | {
    availableModes,
    vrr,
    hardwareDetails,
    focused,
    scale,
    height,
    width,
    refreshRate,
    x,
    y,
    name,
    id,
    mirrorOf,
    currentFormat,
    colorManagementPreset
  }
]')

echo "$monitors_json"
