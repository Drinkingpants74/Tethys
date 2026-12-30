#!/usr/bin/env python3
"""Update the Hyprpaper wallpaper setting from Tethys config."""

import json
import os
import re
import subprocess
import sys

CONFIG_PATH = os.path.expanduser("~/.config/tethys/config.json")
EXTRAS_HYPRPAPER_CONF = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "extras/hyprpaper.conf"
)
USER_HYPRPAPER_CONF = os.path.expanduser("~/.config/hypr/hyprpaper.conf")


def _copy_default_config():
    """Copy extras/hyprpaper.conf to ~/.config/hypr/ if it doesn't exist."""
    os.makedirs(os.path.dirname(USER_HYPRPAPER_CONF), exist_ok=True)
    with open(EXTRAS_HYPRPAPER_CONF, "r") as src:
        content = src.read()
    with open(USER_HYPRPAPER_CONF, "w") as dst:
        dst.write(content)


def _update_wallpaper_block(content, wallpaper_path, monitor_names):
    """Update the wallpaper block in hyprpaper.conf with the new path."""
    new_block = f"wallpaper {{\n    path = {wallpaper_path}\n    fit_mode = cover\n}}"
    return re.sub(
        r"wallpaper\s*\{[^}]+\}",
        new_block,
        content,
        flags=re.DOTALL,
    )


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

    # Copy default config if ~/.config/hypr/hyprpaper.conf doesn't exist
    if not os.path.exists(USER_HYPRPAPER_CONF):
        _copy_default_config()

    # Read the user's hyprpaper.conf
    with open(USER_HYPRPAPER_CONF, "r") as f:
        content = f.read()

    # Update the wallpaper block with detected monitors
    content = _update_wallpaper_block(content, wallpaper, monitor_names)

    # Ensure file ends with a single newline
    content = content.rstrip("\n") + "\n"

    with open(USER_HYPRPAPER_CONF, "w") as f:
        f.write(content)

    print(f"Wallpaper updated: {wallpaper}")


if __name__ == "__main__":
    update_wallpaper()
