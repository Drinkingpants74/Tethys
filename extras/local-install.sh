#!/bin/bash

###################################
# Run file with `sudo` or as Root #
###################################

# Check for `pam.d` folder
if [ ! -d /etc/pam.d/ ]; then
    mkdir -p /etc/pam.d/
fi

# PAM and Polkit files
if [ ! -f /etc/pam.d/polkit-1 ]; then
    cp /usr/share/Tethys/extras/polkit-1 /etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-password ]; then
    cp /usr/share/Tethys/extras/tethys-password /etc/pam.d/
fi

if [ ! -f /etc/pam.d/tethys-fingerprint ]; then
    cp /usr/share/Tethys/extras/tethys-fingerprint /etc/pam.d/
fi

cp /usr/share/Tethys/extras/greetd /etc/pam.d/greetd

if [ ! -d /etc/greetd/ ]; then
    mkdir -p /etc/greetd/
fi
cp /usr/share/Tethys/extras/greetd.toml /etc/greetd/config.toml

if [ ! -d "${HOME}/.config/tethys/" ]; then
    mkdir -p "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/config.json" ]; then
    cp /usr/share/Tethys/extras/config.json "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/BKG.png" ]; then
    cp /usr/share/Tethys/extras/BKG.png "${HOME}/.config/tethys/"
fi

if [ ! -f "${HOME}/.config/tethys/SS.png" ]; then
    cp /usr/share/Tethys/extras/SS.png "${HOME}/.config/tethys/"
fi

if [ ! -f "/etc/systemd/logind.conf.d/99-powerkey.conf" ]; then
    if [ ! -d "/etc/systemd/logind.conf.d/" ]; then
        mkdir -p "/etc/systemd/logind.conf.d/"
    fi
    cp /usr/share/Tethys/extras/99-powerkey.conf "/etc/systemd/logind.conf.d/99-powerkey.conf"
fi

chown ${USER}:${USER} -R "${HOME}/.config/"

chmod +x /usr/share/Tethys/extras/launch-tethys /usr/share/Tethys/extras/local-install.sh /usr/share/Tethys/extras/start-tethys
chmod +x /usr/share/Tethys/helpers/buildTheme.sh /usr/share/Tethys/helpers/updateTheme.sh
