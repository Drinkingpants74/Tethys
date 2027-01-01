#!/bin/bash

set -euo pipefail

## Setup Questions

# Manual Partitioning
printf "Manual Partitioning (y/N): "
read partType
partType=$(echo "$partType" | tr '[:upper:]' '[:lower:]')
if [ "$partType" == "y" ]; then
    partType="y"
    echo "Parition Manually Defined!"
    echo "Ensure p1 and p2 exist on drive."
else
    partType="n"
fi


# Get Install Drive Path
lsblk -f
printf "Enter Devive Path to Edit (/dev/xxx): "
read driveName

# Set Hostname
printf "Hostname: "
read hostname
hostname=$(echo "$hostname" | tr '[:upper:]' '[:lower:]')

# Determine CPU - Conver to Lower Case
printf "CPU Brand (AMD/Intel): "
read cpuBrand
cpuBrand=$(echo "$cpuBrand" | tr '[:upper:]' '[:lower:]')

# Determine Install Type
printf "Install Type (Desktop|Server|Both): "
read installType
extraInstall=""
desktop=""
installAUR=false
installType=$(echo "$installType" | tr '[:upper:]' '[:lower:]')

if [ "$installType" == "desktop" ]; then
    printf "Desktop Environment: "
    read desktop
    desktop=$(echo "$desktop" | tr '[:upper:]' '[:lower:]')
    if [ "$desktop" == "hyperland" ]; then
        echo "Did you perhaps mean 'hyprland' you dumbass?"
        desktop="hyprland"
    fi
    if [ "$desktop" == "cosmic" ]; then
        extraInstall="cosmic"
    elif [ "$desktop" == "kde" ]; then
        extraInstall="plasma"
    elif [ "$desktop" == "gnome" ]; then
        extraInstall="gnome"
    elif [ "$desktop" == "cinnamon" ]; then
        extraInstall="cinnamon"
    elif [ "$desktop" == "xfce" ]; then
        extraInstall="xfce4"
    elif [ "$desktop" == "mate" ]; then
        extraInstall="mate"
    elif [ "$desktop" == "hyprland" ]; then
        extraInstall="hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk networkmanager brightnessctl foot fprintd polkit ttf-liberation pipewire wireplumber pipewire-pulse pipewire-alsa qt5-wayland qt6-wayland udiskie luciole wl-clipboard ffmpeg ffmpegthumbnailer fastfetch btop hyprshot hyprpaper"
    elif [ "$desktop" == "tethys" ]; then
        extraInstall="hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk networkmanager brightnessctl foot fprintd polkit ttf-liberation pipewire wireplumber pipewire-pulse pipewire-alsa qt5-wayland qt6-wayland udiskie luciole quickshell wl-clipboard ffmpeg ffmpegthumbnailer fastfetch btop hyprshot hyprpaper upower power-profiles-daemon greetd uwsm gnome-disk-utility noto-fonts-emoji gnome-keyring jq bc wl-clip-persist ntfsprogs dosfstools exfatprogs btrfs-progs xfsprogs xdg-user-dirs featherpad libatomic"
    else
        echo "No Desktop matched: ${desktop}"
    fi
elif [ "$installType" == "server" ] || [ "$installType" == "both" ]; then
    extraInstall="${extraInstall} openssh"
fi


# Handle LUKS Key
printf "Encrypt Install (Y|n): "
read doEncrypt
doEncrypt=$(echo "$doEncrypt" | tr '[:upper:]' '[:lower:]')
encKey=""
if [ "$doEncrypt" == "y" ] || [ "$doEncrypt" == "" ]; then
    doEncrypt="y"
    printf "Encryption Key: "

    while IFS= read -r -s -n1 char; do
    	if [[ $char == $'\0' ]]; then
    		break
    	fi
    	if [[ $char == $'\177' ]]; then
    		if [ ${#encKey} -gt 0 ]; then
    			encKey="${encKey%?}"
    			printf "\b \b"
    		fi
    	else
    		encKey+="$char"
    		printf '*'
    	fi
    done

    echo ""
else
    doEncrypt="n"
fi

echo "Creating User:"
printf "Username: "
read userName

echo -n "Password:"
userPass=""

while IFS= read -r -s -n1 char; do
    if [[ $char == $'\0' ]]; then
        break
    fi
    if [[ $char == $'\177' ]]; then
        if [ ${#userPass} -gt 0 ]; then
            userPass="${userPass%?}"
            printf "\b \b"
        fi
    else
        userPass+="$char"
        printf '*'
    fi
done

echo ""

# Pick Locale
userLocale="en_US.UTF-8"

# Install CUDA/ROCm
## To Fix

## Main Script

# Set timezone
timedatectl set-timezone America/New_York

# Handle fdisk Setup
if [ "$partType" == "n" ]; then
    sfdisk $driveName <<EOF
label: gpt
size=2GiB, type=U
type=L
EOF
fi

trap 'echo -e "\033[1;31m### Failed: fdisk Setup ###\033[0m" >&2' ERR

# Detect partition suffix (NVMe uses p1/p2, SATA/USB use 1/2)
if [[ $driveName == *nvme* ]]; then
    part1="${driveName}p1"
    part2="${driveName}p2"
else
    part1="${driveName}1"
    part2="${driveName}2"
fi

# Make File Systems
if [ "$doEncrypt" == "y" ]; then
    echo -n "$encKey" | cryptsetup luksFormat --type luks2 -q "${part2}" --key-file -
    echo -n "$encKey" | cryptsetup open "${part2}" root_install  --key-file -
    mkfs.fat -F 32 "${part1}"
    mkfs.ext4 /dev/mapper/root_install
else
    mkfs.fat -F 32 "${part1}"
    mkfs.ext4 "${part2}"
fi

trap 'echo -e "\033[1;31m### Failed: mkfs Setup ###\033[0m" >&2' ERR

# Mount Partitions for Install
if [ "$doEncrypt" == "y" ]; then
    mount /dev/mapper/root_install /mnt
else
    mount "${part2}" /mnt
fi
mount --mkdir "${part1}" /mnt/boot

trap 'echo -e "\033[1;31m### Failed: Mount Failed ###\033[0m" >&2' ERR

# Install Base System
pacstrap -K /mnt base base-devel linux linux-headers linux-firmware networkmanager nano sudo git clang gcc python3 bash-completion ${cpuBrand}-ucode ${extraInstall}

trap 'echo -e "\033[1;31m### Failed: pacstrap Install ###\033[0m" >&2' ERR

# Genertate fstab
genfstab -U /mnt >> /mnt/etc/fstab

trap 'echo -e "\033[1;31m### Failed: fstab Generation ###\033[0m" >&2' ERR

# Execute as chroot `arch-chroot -S /mnt <command>

# Set Time & NTP Server
arch-chroot -S /mnt ln -sf /usr/share/zoneinfo/America/New_York /etc/localtime
arch-chroot -S /mnt hwclock --systohc

trap 'echo -e "\033[1;31m### Failed: Time and NTP ###\033[0m" >&2' ERR

# Generate Locale
arch-chroot -S /mnt sed -i '/en_US.UTF-8 UTF-8/s/^#//g' /etc/locale.gen
arch-chroot -S /mnt locale-gen
cat <<EOF | tee /mnt/etc/locale.conf
LANG="${userLocale}"
EOF

trap 'echo -e "\033[1;31m### Failed: Locale Setup ###\033[0m" >&2' ERR

echo "${hostname}" > /mnt/etc/hostname

# Make sudo account
arch-chroot -S /mnt useradd -m -G wheel ${userName}
echo -n "$userPass" | arch-chroot -S /mnt passwd ${userName} -s
echo '%wheel ALL=(ALL:ALL) ALL' > /mnt/etc/sudoers.d/10-wheel
arch-chroot -S /mnt chmod 0440 /etc/sudoers.d/10-wheel
arch-chroot -S /mnt visudo -cf /etc/sudoers.d/10-wheel

trap 'echo -e "\033[1;31m### Failed: sudo Setup ###\033[0m" >&2' ERR

# Install bootloader
arch-chroot -S /mnt bootctl install
cat <<EOF | tee /mnt/boot/loader/loader.conf
default arch.conf
timeout 3
editor no
EOF

trap 'echo -e "\033[1;31m### Failed: Installing Bootloader ###\033[0m" >&2' ERR

# Gets UUID of Root from Drive Path
# uuid=`lsblk -f | grep -i "${driveName#/dev/}p2" | grep -iEo "[^ ]*-[^ ]*"`

# Strip /dev/ and use the correct partition name
part2_short="${part2#/dev/}"
uuid=$(lsblk -f | grep -i "$part2_short" | grep -iEo "[^ ]*-[^ ]*")

trap 'echo -e "\033[1;31m### Failed: No UUID Found ###\033[0m" >&2' ERR

rootLine="options root=UUID=${uuid} rw"
if [ "$doEncrypt" == "y" ]; then
    sed -i 's/HOOKS=(base systemd /HOOKS=(base systemd sd-encrypt /' /mnt/etc/mkinitcpio.conf
    arch-chroot -S /mnt mkinitcpio -P
    rootLine="options rd.luks.name=${uuid}=root root=/dev/mapper/root rw"
fi

# Create Arch Boot Entry
cat <<EOF | sudo tee /mnt/boot/loader/entries/arch.conf
default arch.conf
timeout 3
editor no
title Arch Linux
linux /vmlinuz-linux
initrd /${cpuBrand}-ucode.img
initrd /initramfs-linux.img
${rootLine}
EOF

trap 'echo -e "\033[1;31m### Failed: Adding Arch Boot Entry ###\033[0m" >&2' ERR

# Install Tethys
if [ "$desktop" == "tethys" ]; then
    arch-chroot -S /mnt git clone https://github.com/Drinkingpants74/Tethys /usr/share/Tethys
    arch-chroot -S /mnt chown -R ${userName}:${userName} /usr/share/Tethys
    arch-chroot -S /mnt git config --global --add safe.directory /usr/share/Tethys
    /mnt/usr/share/Tethys/extras/root-install.sh ${userName} "/mnt"

    # Install YAY for Pi Agent + Brave
    arch-chroot -S -u "${userName}" /mnt git clone https://aur.archlinux.org/yay-bin.git /home/${userName}/yay-bin
    arch-chroot -S -u "${userName}" /mnt bash -c 'cd ~/yay-bin && makepkg -s --noconfirm'
    arch-chroot -S /mnt bash -c "pacman -U --noconfirm /home/${userName}/yay-bin/*.pkg.tar.zst"
    arch-chroot -S -u "${userName}" /mnt yay -Y --gendb
    rm -r /mnt/home/${userName}/yay-bin

    arch-chroot -S -u "${userName}" /mnt xdg-user-dirs-update
fi

# Enable systemd Services
arch-chroot -S /mnt systemctl enable NetworkManager systemd-boot-update systemd-timesyncd

if [ "$installType" == "server" ]; then
    arch-chroot -S /mnt systemctl enable sshd
else
    arch-chroot -S /mnt systemctl enable upower power-profiles-daemon greetd
    arch-chroot -S -u "${userName}" /mnt systemctl --user enable hyprpaper
fi

echo -e "\033[1;32m### Install Complete! ###\033[0m"
echo -e "\033[1;33m###   Please Reboot   ###\033[0m"
