#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch/airootfs"
if [[ "$EUID" -ne 0 ]]; then
    echo "Run this script with sudo: sudo ./scripts/install-system.sh" >&2
    exit 1
fi
if [[ ! -f /etc/arch-release || -d /run/archiso ]]; then
    echo "Run this script inside the installed Arch-based system, not from the live USB." >&2
    exit 1
fi
if [[ ! -f "$PROFILE/usr/lib/os-release" || ! -f "$PROFILE/usr/share/color-schemes/OpenComp-Ember.colors" ]]; then
    echo "OpenComp profile assets are missing. Run the script from the repository root." >&2
    exit 1
fi

echo "Updating the installed base system and installing OpenComp desktop components..."
pacman -Syu --needed --noconfirm \
    base-devel bluez bluez-utils cargo dolphin firefox git intel-ucode iwd kdialog kate konsole ark sudo \
    linux-firmware mesa networkmanager noto-fonts pipewire pipewire-alsa pipewire-pulse \
    power-profiles-daemon qt6-svg qt6-wayland rust sddm zram-generator thermald \
    ttf-dejavu vulkan-intel vulkan-radeon wayland wireplumber xdg-desktop-portal-kde xdg-utils xorg-xwayland

nvidia_gpu="$(lspci 2>/dev/null | grep -Ei 'VGA compatible controller|3D controller' | grep -Ei 'GTX 1650|TU117' || true)"
if [[ -n "$nvidia_gpu" ]]; then
    echo "Detected a Turing-generation GTX 1650. Installing the current Arch open-kernel-module driver."
    pacman -S --needed --noconfirm nvidia-open nvidia-prime nvidia-settings
    install -d -m 0755 /etc/modprobe.d
    cat > /etc/modprobe.d/opencomp-nvidia.conf <<'NVIDIA'
options nvidia_drm modeset=1 fbdev=1
NVIDIA
    if command -v mkinitcpio >/dev/null 2>&1; then mkinitcpio -P; fi
else
    echo "No GTX 1650/TU117 GPU detected. Leaving NVIDIA driver selection unchanged."
fi

echo "Installing OpenComp identity and desktop tools..."
install -D -m 0644 "$PROFILE/usr/lib/os-release" /usr/share/opencomp/opencomp-os-release
rm -f /etc/os-release
cat > /etc/os-release <<'OSRELEASE'
NAME="OpenComp Arch"
PRETTY_NAME="OpenComp Arch (Development)"
ID=opencomp
ID_LIKE=arch
ANSI_COLOR="38;2;255;120;40"
VERSION="Rolling Development"
VERSION_ID="0.1"
HOME_URL="https://github.com/VanillaAreux/OpenComp-Arch"
DOCUMENTATION_URL="https://github.com/VanillaAreux/OpenComp-Arch"
SUPPORT_URL="https://github.com/VanillaAreux/OpenComp-Arch/issues"
BUG_REPORT_URL="https://github.com/VanillaAreux/OpenComp-Arch/issues"
LOGO=opencomp
OSRELEASE
install -D -m 0644 "$PROFILE/usr/share/color-schemes/OpenComp-Ember.colors" /usr/share/color-schemes/OpenComp-Ember.colors
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/metadata.desktop" /usr/share/wallpapers/OpenComp-Ember/metadata.desktop
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg" /usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg
install -D -m 0644 "$PROFILE/usr/share/icons/hicolor/scalable/apps/opencomp.svg" /usr/share/icons/hicolor/scalable/apps/opencomp.svg
install -D -m 0644 "$PROFILE/usr/share/pixmaps/opencomp.svg" /usr/share/pixmaps/opencomp.svg
install -D -m 0644 "$PROFILE/etc/xdg/kdeglobals" /etc/xdg/kdeglobals
install -D -m 0644 "$PROFILE/etc/xdg/autostart/opencomp-welcome.desktop" /etc/xdg/autostart/opencomp-welcome.desktop
install -D -m 0644 "$PROFILE/usr/share/applications/opencomp-ocm-manager.desktop" /usr/share/applications/opencomp-ocm-manager.desktop
install -D -m 0644 "$PROFILE/usr/share/applications/opencomp-welcome.desktop" /usr/share/applications/opencomp-welcome.desktop
install -D -m 0644 "$PROFILE/etc/motd" /etc/motd
install -D -m 0644 "$PROFILE/etc/issue" /etc/issue

cat > /etc/systemd/zram-generator.conf <<'ZRAM'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
ZRAM

echo "Building the OCM Rust application..."
(cd "$ROOT_DIR" && cargo build --release -p ocm)
install -D -m 0755 "$ROOT_DIR/target/release/ocm" /usr/bin/ocm
install -D -m 0755 "$ROOT_DIR/scripts/ocm-manager" /usr/local/bin/opencomp-ocm-manager
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-welcome" /usr/local/bin/opencomp-welcome
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-hardware-report" /usr/local/bin/opencomp-hardware-report

systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable sddm.service
systemctl enable power-profiles-daemon.service
systemctl enable thermald.service
systemctl enable fstrim.timer

if [[ -n "${SUDO_USER:-}" && "${SUDO_USER:-root}" != "root" ]] && command -v runuser >/dev/null 2>&1; then
    user_home="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
    if [[ -n "$user_home" ]]; then
        install -d -o "$SUDO_USER" -g "$SUDO_USER" "$user_home/.config"
        runuser -u "$SUDO_USER" -- kwriteconfig6 --file "$user_home/.config/kdeglobals" --group General --key ColorScheme OpenComp-Ember || true
        runuser -u "$SUDO_USER" -- kwriteconfig6 --file "$user_home/.config/kdeglobals" --group Icons --key Theme breeze-dark || true
    fi
fi

if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi

echo
echo "OpenComp desktop setup completed. Reboot to load the branded desktop and laptop services."
