#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch/airootfs"
if [[ "$EUID" -ne 0 ]]; then echo "Run this script with sudo: sudo ./scripts/install-system.sh" >&2; exit 1; fi
if [[ ! -f /etc/arch-release || -d /run/archiso ]]; then echo "Run this script inside the installed Arch-based system, not from the live USB." >&2; exit 1; fi
if [[ ! -f "$PROFILE/usr/share/color-schemes/OpenComp-Ember.colors" ]]; then echo "OpenComp profile assets are missing. Run the script from the repository root." >&2; exit 1; fi

echo "Updating the installed base system and installing OpenComp desktop components..."
pacman -Syu --needed --noconfirm base-devel bluez bluez-utils cargo dolphin firefox git intel-ucode iwd kdialog kate konsole ark sudo linux-firmware mesa networkmanager noto-fonts pipewire pipewire-alsa pipewire-pulse power-profiles-daemon qt6-svg qt6-wayland rust sddm zram-generator thermald ttf-dejavu vulkan-intel vulkan-radeon wayland wireplumber xdg-desktop-portal-kde xdg-utils xorg-xwayland pciutils sof-firmware

echo "Applying OpenComp operating-system identity..."
cat > /usr/lib/os-release <<'OSRELEASE'
NAME="OpenComp Arch"
PRETTY_NAME="OpenComp Arch (Development)"
ID=opencomp
ID_LIKE=arch
ANSI_COLOR="38;2;255;120;40"
VERSION="Rolling Development"
VERSION_ID="0.1"
HOME_URL="https://github.com/VanillaAreux/OpenComp-Arch"
DOCUMENTATION_URL="https://github.com/VanillaAreux/OpenComp-Arch"
SUPPORT_URL="https://github.com/VanillaAreux/OpenComp-Arch"
BUG_REPORT_URL="https://github.com/VanillaAreux/OpenComp-Arch/issues"
LOGO=opencomp
OSRELEASE

echo "Installing OpenComp Ember desktop, wallpaper, icons, and login branding..."
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/opencomp/opencomp-symbol.svg
install -D -m 0644 "$PROFILE/usr/share/color-schemes/OpenComp-Ember.colors" /usr/share/color-schemes/OpenComp-Ember.colors
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/metadata.desktop" /usr/share/wallpapers/OpenComp-Ember/metadata.desktop
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg" /usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/icons/hicolor/scalable/apps/opencomp.svg
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/pixmaps/opencomp.svg
install -D -m 0644 "$PROFILE/etc/xdg/kdeglobals" /etc/xdg/kdeglobals
install -D -m 0644 "$PROFILE/etc/xdg/plasma-org.kde.plasma.desktop-appletsrc" /etc/xdg/plasma-org.kde.plasma.desktop-appletsrc
install -D -m 0644 "$PROFILE/etc/sddm.conf.d/opencomp-branding.conf" /etc/sddm.conf.d/opencomp-branding.conf
install -D -m 0644 "$PROFILE/usr/share/sddm/themes/breeze/theme.conf.user" /usr/share/sddm/themes/breeze/theme.conf.user
install -D -m 0644 "$PROFILE/etc/xdg/autostart/opencomp-welcome.desktop" /etc/xdg/autostart/opencomp-welcome.desktop
for app in opencomp-installer opencomp-welcome opencomp-driver-assistant opencomp-ocm-manager; do
  install -D -m 0644 "$PROFILE/usr/share/applications/$app.desktop" "/usr/share/applications/$app.desktop"
done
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
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-installer" /usr/local/bin/opencomp-installer
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-driver-assistant" /usr/local/bin/opencomp-driver-assistant

# Network access must be available before NTP can synchronize the clock.
systemctl mask systemd-time-wait-sync.service
systemctl enable NetworkManager.service systemd-timesyncd.service bluetooth.service sddm.service power-profiles-daemon.service thermald.service fstrim.timer
if [[ -n "${SUDO_USER:-}" && "${SUDO_USER:-root}" != "root" ]] && command -v runuser >/dev/null 2>&1; then
  user_home="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
  if [[ -n "$user_home" ]]; then
    install -d -o "$SUDO_USER" -g "$SUDO_USER" "$user_home/.config"
    runuser -u "$SUDO_USER" -- kwriteconfig6 --file "$user_home/.config/kdeglobals" --group General --key ColorScheme OpenComp-Ember || true
    runuser -u "$SUDO_USER" -- kwriteconfig6 --file "$user_home/.config/kdeglobals" --group Icons --key Theme breeze-dark || true
  fi
fi
gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor 2>/dev/null || true
echo "OpenComp desktop setup completed. Reboot to load the branded login screen and desktop."
