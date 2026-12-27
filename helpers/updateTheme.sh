#!/bin/bash

####################################################
# Updates Theme Files for Foot, Pi Agent, and btop #
####################################################


fileName=`jq -r '.settings.theme' ${HOME}/.config/tethys/config.json`
/usr/share/Tethys/helpers/buildTheme.sh /usr/share/Tethys/theme/Available/${fileName}.json

python3 /usr/share/Tethys/helpers/update_wallpaper.py

if [ ! -d "${HOME}/.pi/agent/themes/" ]; then
    mkdir -p "${HOME}/.pi/agent/themes/"
fi
cp /usr/share/Tethys/theme/current/pi.json "${HOME}/.pi/agent/themes/"


if [ ! -d "${HOME}/.config/btop/themes/" ]; then
    mkdir -p "${HOME}/.config/btop/themes/"
fi
cp /usr/share/Tethys/appConfigs/btop.conf "${HOME}/.config/btop/"
cp /usr/share/Tethys/theme/current/btop.theme "${HOME}/.config/btop/themes/current.theme"


if [ ! -d "${HOME}/.config/foot/" ]; then
    mkdir -p "${HOME}/.config/foot/"
fi
cp /usr/share/Tethys/appConfigs/foot.ini "${HOME}/.config/foot/"
