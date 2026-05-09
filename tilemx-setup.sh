#!/bin/bash
# tilemx-setup.sh — Post-Debian-install converter
# Run after a minimal Debian Trixie install (encrypted LVM, "standard system utilities").
# Converts the system into TileMX Sway.
set -euo pipefail

# ── Preflight ──────────────────────────────────────────────────────────────────
if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: tilemx-setup.sh must run as root."
    exit 1
fi

if [ ! -f /etc/debian_version ]; then
    echo "ERROR: This script requires a Debian system."
    exit 1
fi

DEBIAN_CODENAME=$(grep -oP 'VERSION_CODENAME=\K\w+' /etc/os-release 2>/dev/null || true)
if [ "$DEBIAN_CODENAME" != "trixie" ]; then
    echo "WARNING: Expected Debian Trixie, detected '$DEBIAN_CODENAME'. Continue? [y/N]"
    read -r ans; [ "$ans" != "y" ] && exit 0
fi

echo "=== TileMX Setup — $(date) ==="

# ── Package installation ──────────────────────────────────────────────────────
echo ""
echo ">>> Installing packages (this may take a while)..."

apt update -y
DEBIAN_FRONTEND=noninteractive apt install -y --no-install-recommends \
    systemd-resolved \
    systemd-timesyncd \
    sudo \
    locales \
    console-setup \
    keyboard-configuration \
    console-data \
    plymouth \
    plymouth-themes \
    firmware-linux \
    firmware-linux-nonfree \
    firmware-iwlwifi \
    firmware-realtek \
    firmware-atheros \
    firmware-misc-nonfree \
    firmware-intel-sound \
    bluez-firmware \
    network-manager \
    network-manager-gnome \
    iwd \
    wpasupplicant \
    modemmanager \
    usb-modeswitch \
    mobile-broadband-provider-info \
    rfkill \
    sway \
    swaybg \
    swaylock \
    swayidle \
    foot \
    waybar \
    greetd \
    tuigreet \
    fuzzel \
    wlsunset \
    wl-clipboard \
    wl-mirror \
    grim \
    slurp \
    swappy \
    wf-recorder \
    brightnessctl \
    playerctl \
    pipewire \
    pipewire-pulse \
    pipewire-audio \
    wireplumber \
    pulsemixer \
    xdg-desktop-portal \
    xdg-desktop-portal-wlr \
    xwayland \
    polkitd \
    mate-polkit \
    dunst \
    cliphist \
    rofi \
    nwg-bar \
    nwg-look \
    nwg-displays \
    wofi \
    autotiling \
    calcurse \
    kanshi \
    azote \
    btop \
    bibata-cursor-theme \
    bluez \
    blueman \
    tlp \
    udisks2 \
    fastfetch \
    spice-vdagent \
    ffmpeg \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    fonts-noto \
    fonts-noto-color-emoji \
    fonts-font-awesome \
    fonts-material-design-icons-iconfont \
    fonts-dejavu \
    gnome-themes-extra \
    adwaita-icon-theme \
    firefox-esr \
    pavucontrol \
    pcmanfm-qt \
    engrampa \
    imv \
    bash-completion \
    curl \
    wget \
    git \
    pciutils \
    usbutils \
    htop \
    upower \
    xdg-user-dirs

echo ">>> Packages installed."

# ── Deploy user dotfiles to /etc/skel ─────────────────────────────────────────
echo ""
echo ">>> Deploying user configurations..."

SKEL="/etc/skel"
SRC_DOTS="$(dirname "$0")/tilemx-dots/.config"

if [ -d "$SRC_DOTS" ]; then
    cp -r "$SRC_DOTS" "$SKEL/"
    echo "User configs deployed to $SKEL/.config/"
else
    echo "WARNING: dotfiles not found at $SRC_DOTS — skipping user config"
fi

# ── Deploy system configs ─────────────────────────────────────────────────────
SRC_SYSTEM="$(dirname "$0")/tilemx-dots/system"

if [ -d "$SRC_SYSTEM" ]; then
    # greetd config (installed system variant — no autologin)
    cat > /etc/greetd/config.toml <<'GREETD'
[terminal]
vt = 7

[default_session]
command = "tuigreet --remember --time --issue --asterisks --cmd start-sway"
user = "_greetd"
GREETD
    echo "greetd configured (login prompt)."

    # iwd
    if [ -f "$SRC_SYSTEM/etc/iwd/main.conf" ]; then
        mkdir -p /etc/iwd
        cp "$SRC_SYSTEM/etc/iwd/main.conf" /etc/iwd/
    fi

    # vconsole
    if [ -f "$SRC_SYSTEM/etc/vconsole.conf" ]; then
        cp "$SRC_SYSTEM/etc/vconsole.conf" /etc/
    fi

    # profile
    if [ -f "$SRC_SYSTEM/etc/profile.d/zz-tilemx-path.sh" ]; then
        cp "$SRC_SYSTEM/etc/profile.d/zz-tilemx-path.sh" /etc/profile.d/
    fi

    # tilemx scripts and styles
    mkdir -p /usr/share/tilemx
    if [ -d "$SRC_SYSTEM/usr/share/tilemx" ]; then
        cp -r "$SRC_SYSTEM/usr/share/tilemx"/* /usr/share/tilemx/
    fi

    # wallpapers
    mkdir -p /usr/share/wallpapers
    if [ -d "$SRC_SYSTEM/usr/share/wallpapers" ]; then
        cp "$SRC_SYSTEM/usr/share/wallpapers"/*.png /usr/share/wallpapers/ 2>/dev/null || true
    fi

    # systemd user services
    mkdir -p /usr/lib/systemd/user
    if [ -d "$SRC_SYSTEM/usr/lib/systemd/user" ]; then
        cp "$SRC_SYSTEM/usr/lib/systemd/user"/* /usr/lib/systemd/user/
    fi

    echo "System configs deployed."
else
    echo "WARNING: system configs not found at $SRC_SYSTEM — skipping"
fi

# ── Permissions & ownership for tilemx scripts ────────────────────────────────
chmod +x /usr/share/tilemx/scripts/*.sh 2>/dev/null || true
chmod +x /usr/share/tilemx/scripts/*.py 2>/dev/null || true

# ── Enable services ───────────────────────────────────────────────────────────
echo ""
echo ">>> Enabling services..."

systemctl enable greetd 2>/dev/null || true
systemctl enable NetworkManager 2>/dev/null || true
systemctl enable systemd-resolved 2>/dev/null || true
systemctl enable systemd-timesyncd 2>/dev/null || true
systemctl enable tlp 2>/dev/null || true
systemctl enable bluetooth 2>/dev/null || true

# Disable iwd if NM is primary; NM will manage wifi via its iwd backend
systemctl disable iwd 2>/dev/null || true

# Enable user-level pipewire + wireplumber (per-user, not system-wide).
# Create the symlink for seatd/greetd compatibility.
loginctl enable-linger 2>/dev/null || true

# Create /usr/bin/start-sway if greetd needs it
if [ ! -f /usr/bin/start-sway ]; then
    cat > /usr/bin/start-sway <<'START'
#!/bin/sh
exec sway
START
    chmod +x /usr/bin/start-sway
fi

# ── Keyboard ──────────────────────────────────────────────────────────────────
echo ""
echo ">>> Configuring keyboard..."
setupcon --force --save 2>/dev/null || true

# ── Finalize ───────────────────────────────────────────────────────────────────
echo ""
echo "=== TileMX setup complete. ==="
echo "Reboot and you should see the greetd login screen."
echo "After login, Sway will start with the TileMX theme."