# Tethys Shell - Alpha

The Tethys Shell is a single Quickshell instance that handles everything in the system; Status Bars, Panels, Overlays, Menus, etc.

Currently in **Alpha** status while still being built and tested.

## File Locations
#### [Extras](extras/README.md) - Extra Files for managing the system
#### [Hyprland](hypr/README.md) - Hyperland Config Files
#### [Quickshell](quickshell)
* [Universe](quickshell/Universe/README.md) - Global Functions for Color, Geometry, etc.
* [Widgets](quickshell/Widgets/README.md) - Reusable Widget Items (Buttons, Toggles, etc.)
* [Apps](quickshell/Apps/README.md) - Apps, Panel Widgets, and Services
#### [Theme](theme/README.md) - Theme Settings

## Full Install (Arch + Tethys)
Automates the install of Arch Linux and Tethys

### Recommended Method
1. Boot the Arch Linux Installer
2. Connect to Network
3. Use `curl` or `wget` to download [archInstall.sh](extras/archInstall.sh)
4. Run the Install Script

### Non-curl/wget Method
**Before Booting Arch Installer**
1. Download [archInstall.sh](extras/archInstall.sh)
2. Put on USB Drive

**After Booting Arch Installer**
1. Connect to Network
2. Mount the USB Drive *OUTSIDE OF* `/mnt` (Recommend /run/media/<user>)
3. Run the Install Script


## Install on Existing Arch System
1. Use `curl` or `wget` to download [local-install.sh](extras/local-install.sh)
2. Run the following Commands:
```
chmod +x local-install.sh
sudo ./local-install.sh
```
3. Run the Install Script as Root/Sudo
4. Reboot


## Roadmap
### 1. Get it Working
- [x] Build Essential Quickshell Widgets
- [X] Build Hyprland Configs
- [X] Install on Real Hardware
### 2. *(You Are Here)* Polish UX
- [ ] Improve Widgets
- [ ] Finish Keybinds
### 3. Polish UI
- [ ] More Themes
- [ ] Improve Glassy/Transparent look
