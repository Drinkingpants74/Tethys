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

# Startup Script for Shell
if [ ! -f /mnt/usr/bin/start-tethys ]; then
    if [ ! -d /mnt/usr/bin/ ]; then
        mkdir -p /mnt/usr/bin/
    fi
    cp /mnt/usr/share/Tethys/extras/start-tethys /mnt/usr/bin/
fi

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

## Add greetd support or place `exec start-tethys` in `.bashrc`
