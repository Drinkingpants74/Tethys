# Changelog

## 01/01/26
* App Launcher - Added support for hiding System Apps (Qt Testing, uuctl, etc.) | Fuzzy Searching (Names & Keywords)
                  Improved Search Bar Theming
* Desktop Files - Added Settings Desktop file to launch Settings widget
* Added Keybinds - File Explorer & Web Browser (Will use User Defaults in Future Versions)

## 12/31/26
* Display Settings - Hitting "apply" in Settings now saves to `monitors.conf`
* PAM/Polkit - Improved popup reliability
* App Launcher - Unified Highlighting | Arrow Keys can now move through list
* Wallpaper - Added Check to ensure `hyprpaper` systemd service is running on start

## 12/30/26
* xdg-portal - Fix Secrets not being linked to Keyring
* Fingerprint - Add fingerprint support to Settings
* Settings - New Power Settings

## 12/28/26
* Battery Icon - Supports Vertical & Horizontal modes | Improved Spacing | Changed Color Meanings
* New Themes - Dark (Black) & Light (White)
* Settings - Added Network Settings | Supports Multiple Connections
* Login - Fixed User Selector Theming
* `local-install.sh` - Now handles FULL install on existing Arch systems
* Update `manifest.json` - Removed unused `version` numbers
* Emoji Picker Widget - Searchable Emoji Selector
* Clipboard Improvements - Clipboard Persists across Window Closing
* Hyprpaper - Fixed Broken Default Config File
* HDR Support - `monitors.conf` control only

## 12/27/26
* Display Settings - Improved Multi-Monitor Support | Added Resolution and Refresh Rate Changing
* Keybind Viewer - Shows System Keybinds

## 12/26/26
* Password Prompt - Fixed not reappearing when called a second time
* Network Widget - Fixed Passwords not being properly accepted
* Launcher - Fixed Launcher not updating mid-session
* Power Button - Fixed Instant Shutdown on Power Key
* Installer - Added Emoji Font for Emoji Rendering Support
* `Tethys.lua` - Removed "Test Files"
* Installed on Real Hardware - Fully Functioning (Needs Polish)
* Display Settings - `monitors.conf` in `.config/tethys/` folder | Editable in Settings App
* Settings - Added Display Settings | Supports Multi-Monitor Setups

## 12/24/26
* Login - Added User Picker
* Installers - Added `chmod +x` to be applied to relevant scripts on install


## 12/23/26
* Keybinds - Workspace Switching, Hide Panel, MacOS Style App and System Controls
* Idle - Added Suspend Timer to put system to sleep
* BKG & SS - Added Background and Screensaver Images
* `greetd` Login - Launches a `greetd` graphical session for login
* Moved Files - Theme definitions moved to root folder for Login access
* `helpers/` - Helper Scripts for setting/updating app themes outside of Quickshell
* `start-tethys` - Now updates the session before running `launch-tethys`
* `launch-tethys` - Updates Themes, then Launches shell using `uwsm` after `greetd`

## 12/22/26
* Audio Controls - Fixed Mute Key | Mute only Stops sound, no longer sets Volume to `0`
* Hyprland - Added Border Theme & Animations | Added `theme.lua` and `clipboard.lua` to imports
* `archInstall.sh` - Fixed missing `fi` for if statements
* Rename Directory - Renamed to `shell` to differentiate for when the `login` shell is added
* `install.sh` - Split into two files; `root-install.sh` for Arch Installer, `local-install.sh` for existing systems
* Idle - Fixed wrong password not allowing another attempt
* Network - Fixed Widget not allowing Password entry for new networks
* Keybinds - Added `Refresh`, Window (`Super + Q`) and Tab (`Super + W`) Close, and Saving (`Super + S`)

## 12/21/26 - Update 2
* Network Widget - Now Supports 2+ Connections (Wired + Wireless)
* Idle - Fixed Display turning back on immediately after turning off

## 12/21/26 - Update 1
* App Launcher - Now supports `Enter to Open`
* Battery - Switches to `Power Saving` when unplugged from a charger, and goes back to `Balanced` when plugged in
* Idle - `IdleHandler` Replaced `IdleScreen` for better Idle handling and ScreenSaver summoning
* Screensaver - Separate Screensaver & Lock Times in Config | Supports Fingerprint and Password
* Notifications - Notifications now connected up
* OSD - Moved to Bottom of Screen
* Config - Added `Wallpaper` and `Screensaver` file locations
* `install.sh` - Handles copying important files
* Polkit/PAM - Rebuilt for better support
