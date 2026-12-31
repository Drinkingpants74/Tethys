#!/bin/bash

python3 /usr/share/Tethys/helpers/update_wallpaper.py
systemctl --user restart hyprpaper

/usr/share/Tethys/helpers/updateTheme.sh
/usr/share/Tethys/helpers/updateFoot.sh
