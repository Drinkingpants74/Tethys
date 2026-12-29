#!/bin/bash

###################################
# Run file with `sudo` or as Root #
###################################

if [[ $EUID != 0 ]]; then
   echo "This script must be run as root"
   exit 1
fi

sudo pacman -Sy --noconfirm --needed networkmanager nano sudo git clang gcc python3 bash-completion hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk networkmanager brightnessctl foot fprintd polkit ttf-liberation pipewire wireplumber pipewire-pulse pipewire-alsa qt5-wayland qt6-wayland udiskie luciole quickshell wl-clipboard ffmpeg ffmpegthumbnailer fastfetch btop hyprshot hyprpaper upower power-profiles-daemon greetd uwsm gnome-disk-utility noto-fonts-emoji gnome-keyring

git clone https://github.com/Drinkingpants74/Tethys /usr/share/Tethys
chown -R ${USER}:${USER} /usr/share/Tethys
git config --global --add safe.directory /usr/share/Tethys

/usr/share/Tethys/extras/root-install.sh ${USER} ""

systemctl enable NetworkManager
systemctl enable systemd-boot-update
systemctl enable systemd-timesyncd # Replaces `timedatectl set-ntp true`
systemctl enable upower
systemctl enable power-profiles-daemon
systemctl enable greetd
