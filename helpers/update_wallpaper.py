#!/usr/bin/env python3
"""Update the Hyprpaper wallpaper setting from Tethys config."""

import json
import os
import re
import sys

CONFIG_PATH = os.path.expanduser("~/.config/tethys/config.json")
HYPRPAPER_CONF = os.path.expanduser("~/.config/hypr/hyprpaper.conf")


def update_wallpaper():
    # Read Tethys config
    if not os.path.exists(CONFIG_PATH):
        print(f"Error: Config file not found: {CONFIG_PATH}")
        sys.exit(1)

    with open(CONFIG_PATH, "r") as f:
        config = json.load(f)

    wallpaper = config.get("wallpaper")
    if not wallpaper:
        print("Error: No 'wallpaper' key found in config")
        sys.exit(1)

    # Ensure hypr directory exists
    os.makedirs(os.path.dirname(HYPRPAPER_CONF), exist_ok=True)

    # Read existing hyprpaper.conf if it exists
    if os.path.exists(HYPRPAPER_CONF):
        with open(HYPRPAPER_CONF, "r") as f:
            content = f.read()
        # Replace any existing wallpaper lines
        content = re.sub(
            r"^wallpaper\s*=\s*,\s*.+$",
            f"wallpaper = , {wallpaper}",
            content,
            flags=re.MULTILINE,
        )
    else:
        content = ""

    # Ensure there's a wallpaper line (add if none existed)
    if "wallpaper" not in content:
        content = content.rstrip("\n") + f"wallpaper = , {wallpaper}" + "\n"
    else:
        # Make sure file ends with newline
        content = content.rstrip("\n") + "\n"

    with open(HYPRPAPER_CONF, "w") as f:
        f.write(content)

    print(f"Wallpaper updated: {wallpaper}")


if __name__ == "__main__":
    update_wallpaper()
