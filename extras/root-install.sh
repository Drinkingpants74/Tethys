#!/bin/bash

#####################################
# Meant to be run as Installer Root #
#####################################

# Check for `pam.d` folder
if [ ! -d /mnt/etc/pam.d/ ]; then
    mkdir -p /mnt/etc/pam.d/
fi

# PAM and Polkit files
if [ ! -f /mnt/etc/pam.d/polkit-1 ]; then
    cp /mnt/usr/share/Tethys/extras/polkit-1 /mnt/etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-password ]; then
    cp /mnt/usr/share/Tethys/extras/tethys-password /mnt/etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-fingerprint ]; then
    cp /mnt/usr/share/Tethys/extras/tethys-fingerprint /mnt/etc/pam.d/
fi

cp /mnt/usr/share/Tethys/extras/greetd /mnt/etc/pam.d/greetd

if [ ! -d /etc/greetd/ ]; then
    mkdir -p /mnt/etc/greetd/
fi
cp /mnt/usr/share/Tethys/extras/greetd.toml /mnt/etc/greetd/config.toml

if [ ! -d "/mnt/home/${1}/.config/tethys/" ]; then
    mkdir -p "/mnt/home/${1}/.config/tethys/"
fi

if [ ! -f "/mnt/home/${1}/.config/tethys/config.json" ]; then
    cp /mnt/usr/share/Tethys/extras/config.json "/mnt/home/${1}/.config/tethys/"
fi

if [ ! -f "/mnt/home/${1}/.config/tethys/BKG.png" ]; then
    cp /mnt/usr/share/Tethys/extras/BKG.png "/mnt/home/${1}/.config/tethys/"
fi

if [ ! -f "/mnt/home/${1}/.config/tethys/SS.png" ]; then
    cp /mnt/usr/share/Tethys/extras/SS.png "/mnt/home/${1}/.config/tethys/"
fi

if [ ! -f "/mnt/etc/systemd/logind.conf.d/99-powerkey.conf" ]; then
    if [ ! -d "/mnt/etc/systemd/logind.conf.d/" ]; then
        mkdir -p "/mnt/etc/systemd/logind.conf.d/"
    fi
    cp /mnt/usr/share/Tethys/extras/99-powerkey.conf "/mnt/etc/systemd/logind.conf.d/99-powerkey.conf"
fi

arch-chroot -S /mnt chown ${1}:${1} -R "/home/${1}/.config/"

chmod +x /mnt/usr/share/Tethys/extras/launch-tethys /mnt/usr/share/Tethys/extras/local-install.sh /mnt/usr/share/Tethys/extras/start-tethys
chmod +x /mnt/usr/share/Tethys/helpers/buildTheme.sh /mnt/usr/share/Tethys/helpers/updateTheme.sh
