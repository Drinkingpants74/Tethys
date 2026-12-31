#!/bin/bash

###################################
# Run file with `sudo` or as Root #
###################################

if [[ $EUID != 0 ]]; then
   echo "This script must be run as root"
   exit 1
fi

cd;

sudo pacman -Sy --noconfirm --needed base-devel git networkmanager nano sudo git clang gcc python3 bash-completion hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk networkmanager brightnessctl foot fprintd polkit ttf-liberation pipewire wireplumber pipewire-pulse pipewire-alsa qt5-wayland qt6-wayland udiskie luciole quickshell wl-clipboard ffmpeg ffmpegthumbnailer fastfetch btop hyprshot hyprpaper upower power-profiles-daemon greetd uwsm gnome-disk-utility noto-fonts-emoji gnome-keyring jq bc wl-clip-persist ntfsprogs dosfstools exfatprogs btrfs-progs xfsprogs

git clone https://github.com/Drinkingpants74/Tethys /usr/share/Tethys
chown -R ${USER}:${USER} /usr/share/Tethys
git config --global --add safe.directory /usr/share/Tethys

/usr/share/Tethys/extras/root-install.sh ${USER} ""

systemctl enable NetworkManager systemd-boot-update systemd-timesyncd upower  power-profiles-daemon greetd
systemctl --user enable hyprpaper

git clone https://aur.archlinux.org/yay-bin.git
cd yay-bin
sudo -u ${USER} makepkg
pacman -U --noconfirm *.pkg.tar.zst
cd;
rm -r yay-bin/
yay -Y --gendb

echo -e "\033[1;32m### Install Complete! ###\033[0m"
echo -e "\033[1;33m###   Please Reboot   ###\033[0m" 
