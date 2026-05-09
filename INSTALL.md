# TileMX — Debian-based installation

## Strategy

Abandonamos Calamares + live-build. Usamos el instalador de Debian como base
y un script post-install (`tilemx-setup.sh`) que convierte una instalación
mínima de Debian en TileMX Sway.

## Prerequisites

- ISO de Debian 13 (Trixie): `/home/gary/TileOS/Debian/`
- Este repo en un USB o segundo disco accesible desde el sistema instalado

## Installation flow

### Step 1: Install Debian minimal

Boot from the Debian ISO. In the installer:

1. **Language**: English (or your preference)
2. **Location**: your country
3. **Keyboard**: Latin American (la-latam1) or your layout
4. **Network**: configure if available
5. **Partitioning**: "Guided - use entire disk and set up encrypted LVM"
   - Choose your disk
   - Choose "separate /home" or "all in one" (both work)
   - Enter LUKS passphrase (you'll need this on every boot)
6. **Tasksel**: ONLY "standard system utilities"
   - Do NOT select any desktop environment
7. **GRUB**: install to the master boot record / EFI partition

Reboot into the installed system. You'll get a text console login.

### Step 2: Run tilemx-setup.sh

Login as root, then:

```bash
# Mount the USB/media with this repo
mount /dev/sdX1 /mnt
cd /mnt/TileOS

# Run the setup script
./tilemx-setup.sh
```

The script will:
1. Install ~100 packages (sway, waybar, foot, pipewire, etc.)
2. Deploy user configurations to /etc/skel/
3. Deploy system configurations (greetd, iwd, wallpapers)
4. Enable services (greetd, NetworkManager, bluetooth, etc.)

### Step 3: Reboot

```bash
reboot
```

You should see:
1. LUKS passphrase prompt (from initramfs or GRUB, depending on config)
2. greetd login screen (tuigreet TUI)
3. Login → Sway starts with TileMX axolotl theme

## File structure

```
tilemx-setup.sh          # Post-install conversion script
tilemx-dots/             # Reference copy of all configs
  .config/               # User dotfiles → /etc/skel/.config/
    sway/                # Sway WM configs
    waybar/              # Waybar configs
    foot/                # Terminal config
    fuzzel/              # App launcher
    wofi/                # Secondary launcher
    gtk-3.0/             # GTK theme
    tilemx/              # TileMX theme (colors)
  system/                # System configs
    etc/
      greetd/config.toml # Display manager
      iwd/main.conf      # WiFi daemon
      profile.d/         # PATH additions
      vconsole.conf      # Console keymap
    usr/
      share/
        tilemx/scripts/  # Sway helper scripts
        tilemx/styles/   # CSS/Xresources
        wallpapers/      # TileMX wallpapers
      lib/systemd/user/  # User services (waybar-restart)
```

## Packages installed

The script installs the same package set as `desktop.list.chroot` minus:
- `live-boot`, `live-config`, `live-config-systemd` (live ISO only)
- `calamares`, `calamares-settings-debian` (installer)
- QML modules (Calamares dependency)
- GRUB/bootloader packages (handled by Debian installer)
- `cryptsetup` packages (already present from encrypted LVM)

## What's NOT needed anymore

- ❌ `calamares-settings-tileos-sway` reference configs
- ❌ `build` (live-build script)
- ❌ `config/hooks/` (all live-build hooks)
- ❌ `config/bootloaders/` (live ISO GRUB theme)
- ❌ `config/includes.binary/` (ISO metadata)
- ❌ `bootloader-issue.txt` (debug history)
- ❌ `calamares-modules/` (custom Calamares modules)
- ❌ All Calamares config under `etc/calamares/`
