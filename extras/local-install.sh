#!/bin/bash

###################################
# Run file with `sudo` or as Root #
###################################

git pull

# Check for `pam.d` folder
if [ ! -d /etc/pam.d/ ]; then
    mkdir -p /etc/pam.d/
fi

# PAM and Polkit files
if [ ! -f /etc/pam.d/polkit-1 ]; then
    cp extras/polkit /etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-password ]; then
    cp extras/tethys-password /etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-fingerprint ]; then
    cp extras/tethys-fingerprint /etc/pam.d/
fi

# Startup Script for Shell
if [ ! -f /usr/bin/start-tethys ]; then
    if [ ! -d /usr/bin/ ]; then
        mkdir -p /usr/bin/
    fi
    cp extras/start-tethys /usr/bin/
fi

if [ ! -d "${HOME}/.config/tethys/" ]; then
    mkdir -p "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/config.json" ]; then
    cp extras/config.json "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/BKG.png" ]; then
    cp extras/BKG.png "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/SS.png" ]; then
    cp extras/SS.png "${HOME}/.config/tethys/"
fi

## Add greetd support or place `exec start-tethys` in `.bashrc`
