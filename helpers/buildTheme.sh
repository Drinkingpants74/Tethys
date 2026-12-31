#!/bin/bash

# Parse JSON file (requires jq)
json_file="$1"
if ! command -v jq &> /dev/null; then
    echo "Error: jq is required. Install it with your package manager."
    exit 1
fi

# Helper: extract a value from JSON, strip surrounding quotes and leading '#'
json_val() {
    jq -r "$1" "$json_file" | sed 's/^"//;s/"$//;s/^#//'
}

# Colors section
declare base="$(json_val '.colors.base')"
declare surface="$(json_val '.colors.surface')"
declare text="$(json_val '.colors.text')"
declare accent="$(json_val '.colors.accent')"

# Palette section
declare black="$(json_val '.palette.black')"
declare red="$(json_val '.palette.red')"
declare green="$(json_val '.palette.green')"
declare yellow="$(json_val '.palette.yellow')"
declare blue="$(json_val '.palette.blue')"
declare magenta="$(json_val '.palette.magenta')"
declare cyan="$(json_val '.palette.cyan')"
declare white="$(json_val '.palette.white')"

gsettings set org.gnome.desktop.interface color-scheme "prefer-$(json_val '.style')"

# Get template directory (same directory as this script, relative to script location)
template_dir="/usr/share/Tethys/theme/Templates"

# Ensure output directory exists
mkdir -p "/usr/share/Tethys/theme/current"

# Loop through every template and produce output files
for tmpl in "$template_dir"/*; do
    [ -f "$tmpl" ] || continue

    filename="$(basename "$tmpl")"
    output_file="/usr/share/Tethys/theme/current/$filename"

    sed \
        -e "s/{{ base }}/$base/g" \
        -e "s/{{ surface }}/$surface/g" \
        -e "s/{{ text }}/$text/g" \
        -e "s/{{ accent }}/$accent/g" \
        -e "s/{{ black }}/$black/g" \
        -e "s/{{ red }}/$red/g" \
        -e "s/{{ green }}/$green/g" \
        -e "s/{{ yellow }}/$yellow/g" \
        -e "s/{{ blue }}/$blue/g" \
        -e "s/{{ magenta }}/$magenta/g" \
        -e "s/{{ cyan }}/$cyan/g" \
        -e "s/{{ white }}/$white/g" \
        "$tmpl" > "$output_file" || { echo "Error: failed to generate $output_file"; exit 1; }

    echo "Generated: $output_file"
done
