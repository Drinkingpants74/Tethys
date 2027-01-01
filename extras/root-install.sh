#!/bin/bash

#####################################
# Meant to be run as Installer Root #
#####################################

startingDir=$2

# Check for `pam.d` folder
if [ ! -d $startingDir/etc/pam.d/ ]; then
    mkdir -p $startingDir/etc/pam.d/
fi

# PAM and Polkit files
if [ ! -f $startingDir/etc/pam.d/polkit-1 ]; then
    cp $startingDir/usr/share/Tethys/extras/polkit-1 $startingDir/etc/pam.d/
fi

if [ ! -f $startingDir/etc/pam.d/tethys-password ]; then
    cp $startingDir/usr/share/Tethys/extras/tethys-password $startingDir/etc/pam.d/
fi

/usr/share/Tethys/extras/10-fprintd.rules

if [ ! -f $startingDir/etc/pam.d/tethys-fingerprint ]; then
    cp $startingDir/usr/share/Tethys/extras/tethys-fingerprint $startingDir/etc/pam.d/
fi

cp $startingDir/usr/share/Tethys/extras/greetd $startingDir/etc/pam.d/greetd

if [ ! -d $startingDir/etc/greetd/ ]; then
    mkdir -p $startingDir/etc/greetd/
fi
cp $startingDir/usr/share/Tethys/extras/greetd.toml $startingDir/etc/greetd/config.toml


if [ ! -f "$startingDir/etc/polkit-1/rules.d/10-fprintd.rules" ]; then
    if [ ! -d "$startingDir/etc/polkit-1/rules.d/" ]; then
        mkdir -p "$startingDir/etc/polkit-1/rules.d/"
    fi
    cp $startingDir/usr/share/Tethys/extras/10-fprintd.rules "$startingDir/etc/polkit-1/rules.d/"
fi


if [ ! -d "$startingDir/home/${1}/.config/tethys/" ]; then
    mkdir -p "$startingDir/home/${1}/.config/tethys/"
fi

if [ ! -f "$startingDir/home/${1}/.config/tethys/config.json" ]; then
    cp $startingDir/usr/share/Tethys/extras/config.json "$startingDir/home/${1}/.config/tethys/"
fi

if [ ! -f "$startingDir/home/${1}/.config/tethys/BKG.png" ]; then
    cp $startingDir/usr/share/Tethys/extras/BKG.png "$startingDir/home/${1}/.config/tethys/"
fi

if [ ! -f "$startingDir/home/${1}/.config/tethys/SS.png" ]; then
    cp $startingDir/usr/share/Tethys/extras/SS.png "$startingDir/home/${1}/.config/tethys/"
fi

if [ ! -f "$startingDir/etc/systemd/logind.conf.d/99-powerkey.conf" ]; then
    if [ ! -d "$startingDir/etc/systemd/logind.conf.d/" ]; then
        mkdir -p "$startingDir/etc/systemd/logind.conf.d/"
    fi
    cp $startingDir/usr/share/Tethys/extras/99-powerkey.conf "$startingDir/etc/systemd/logind.conf.d/99-powerkey.conf"
fi

if [ ! -f "$startingDir/home/${1}/.config/hypr/hyprpaper.conf" ]; then
    if [ ! -d "$startingDir/home/${1}/.config/hypr/" ]; then
        mkdir -p "$startingDir/home/${1}/.config/hypr/"
    fi
    cp $startingDir/usr/share/Tethys/extras/hyprpaper.conf "$startingDir/home/${1}/.config/hypr/hyprpaper.conf"
fi

if [ ! -f "$startingDir/home/${1}/.config/xdg-desktop-portal/hyprland-portals.conf" ]; then
    if [ ! -d "$startingDir/home/${1}/.config/xdg-desktop-portal/" ]; then
        mkdir -p "$startingDir/home/${1}/.config/xdg-desktop-portal/"
    fi
    cp $startingDir/usr/share/Tethys/extras/hyprland-portals.conf "$startingDir/home/${1}/.config/xdg-desktop-portal/hyprland-portals.conf"
fi

if [ "$startingDir" == "/mnt" ]; then
    arch-chroot -S /mnt chown ${1}:${1} -R "/home/${1}/.config/"
else
    chown ${1}:${1} -R "/home/${1}/.config/"
fi

# Deprecated
# chmod +x $startingDir/usr/share/Tethys/extras/launch-tethys $startingDir/usr/share/Tethys/extras/local-install.sh $startingDir/usr/share/Tethys/extras/start-tethys
# chmod +x $startingDir/usr/share/Tethys/helpers/buildTheme.sh $startingDir/usr/share/Tethys/helpers/updateTheme.sh
