# tilemx-setup

**Post-install script that converts a minimal Debian 13 (Trixie) into TileMX Sway.**

Run this after a clean Debian install (encrypted LVM, "standard system utilities").
The script installs all packages, deploys the axolotl theme, and configures greetd
so you boot straight into a working Sway desktop.

## Quick start

```bash
# 1. Install Debian 13 minimal
#    Partitioning: "Guided - use entire disk and set up encrypted LVM"
#    Tasksel: ONLY "standard system utilities"

# 2. Boot into the installed system, login as root

# 3. Run the setup script
./tilemx-setup.sh

# 4. Reboot → greetd login → TileMX Sway
reboot
```

## What it does

- Installs ~100 packages (Sway, Waybar, Foot, PipeWire, Firefox, fonts, firmware)
- Deploys user dotfiles to `/etc/skel/` (Sway configs, Waybar, Foot, GTK theme)
- Deploys the axolotl color theme and wallpapers
- Configures greetd + tuigreet as the login manager
- Enables services (NetworkManager, Bluetooth, TLP, systemd-resolved)

## File structure

```
tilemx-setup.sh          # Main script
tilemx-dots/             # Dotfiles and system configs
  .config/               # → /etc/skel/.config/
    sway/                #   Sway WM: keybindings, modes, autostart
    waybar/              #   Bar: workspace buttons, tray, clock
    foot/                #   Terminal: font, colors, opacity
    fuzzel/              #   App launcher
    wofi/                #   Grid launcher (drun)
    gtk-3.0/             #   GTK theme settings
    tilemx/              #   Axolotl color palette
  system/                # → /etc/ + /usr/share/
    etc/greetd/          #   Display manager config
    etc/iwd/             #   WiFi daemon
    etc/profile.d/       #   PATH additions
    usr/share/tilemx/    #   Helper scripts + styles
    usr/share/wallpapers/#   TileMX wallpapers
```

## Requirements

- Debian 13 (Trixie) installed with encrypted LVM
- Root access
- Internet connection (for apt)

## License

GPL-3.0
