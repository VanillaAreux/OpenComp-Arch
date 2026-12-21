#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch/airootfs"
if [[ "$EUID" -ne 0 ]]; then echo "Run this script inside sudo: sudo ./scripts/install-system.sh" >&2; exit 1; fi
if [[ ! -f /etc/arch-release || ( -d /run/archiso && "${OPENCOMP_INSTALL_IN_CHROOT:-0}" != "1" ) ]]; then echo "Run this script inside the installed Arch-based system, not from the live USB." >&2; exit 1; fi
if [[ ! -f "$PROFILE/etc/motd" ]]; then echo "OpenComp assets are missing. Run the script from the repository root." >&2; exit 1; fi

echo "Installing KDE Plasma, OpenComp integration, Bridge runtimes, and application suite..."
# Wine is hosted in Arch multilib. Enable it before resolving Bridge packages.
sed -i '/^#\[multilib\]/,/^#Include/s/^#//' /etc/pacman.conf
packages=(
  # KDE Plasma desktop and core utilities
  plasma-meta plasma-workspace plasma-desktop kwin plasma-nm plasma-pa
  powerdevil bluedevil plasma-systemmonitor plasma-disks partitionmanager
  spectacle gwenview okular kcalc konsole kde-gtk-config breeze-gtk
  sddm-kcm xdg-desktop-portal-kde kio-admin kio-extras ffmpegthumbs
  kdegraphics-thumbnailers dolphin ark
  # Browser, terminal, archive formats, and everyday desktop apps
  firefox kate loupe mpv vlc baobab seahorse filelight
  unzip zip 7zip unrar
  # KDE software center and Flatpak integration
  discover packagekit-qt6 flatpak
  # Office, documents, and printing
  libreoffice-fresh cups cups-filters ipp-usb sane avahi nss-mdns
  # Hardware, laptop, networking, and system utilities
  networkmanager iwd bluez bluez-utils fwupd acpid iio-sensor-proxy
  libinput v4l-utils brightnessctl power-profiles-daemon thermald
  pciutils usbutils parted btrfs-progs dosfstools ntfs-3g
  zram-generator systemd-timesyncd
  # Media, graphics, fonts, and desktop integration
  ffmpeg breeze papirus-icon-theme adw-gtk-theme
  noto-fonts noto-fonts-emoji ttf-dejavu
  pipewire pipewire-alsa pipewire-pulse wireplumber playerctl
  qt6-svg qt6-wayland wayland xorg-xwayland
  mesa mesa-utils vulkan-tools vulkan-intel vulkan-radeon
  libva-utils intel-media-driver libva-mesa-driver
  # Developer and command-line essentials
  base-devel git curl wget openssh nano vim htop fastfetch
  bash-completion man-db man-pages
  # Compatibility runtimes
  wine winetricks shared-mime-info desktop-file-utils
  python tk cargo rust dconf gsettings-desktop-schemas
  gnome-keyring polkit-kde-agent sddm sudo xdg-utils
)
pacman -Syu --needed --noconfirm "${packages[@]}"

# Remove obsolete desktop packages and configuration on upgrades.
legacy_desktop=()
for package in niri waybar; do
  if pacman -Qq "$package" >/dev/null 2>&1; then legacy_desktop+=("$package"); fi
done
if ((${#legacy_desktop[@]})); then pacman -Rns --noconfirm "${legacy_desktop[@]}"; fi
LEGACY_BACKUP="/var/backups/opencomp-desktop-migration/$(date +%Y%m%d-%H%M%S)"
for home in /home/*; do
  [[ -d "$home/.config" ]] || continue
  user=$(basename "$home")
  for cfg in niri waybar; do
    [[ -e "$home/.config/$cfg" ]] || continue
    install -d -m 0700 "$LEGACY_BACKUP"
    tar -czf "$LEGACY_BACKUP/$user-$cfg.tar.gz" -C "$home/.config" "$cfg"
    rm -rf -- "$home/.config/$cfg"
  done
done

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

install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/opencomp/opencomp-symbol.svg
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/icons/hicolor/scalable/apps/opencomp.svg
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" /usr/share/pixmaps/opencomp.svg
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/metadata.desktop" /usr/share/wallpapers/OpenComp-Ember/metadata.desktop
install -D -m 0644 "$PROFILE/usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg" /usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg
install -D -m 0644 "$PROFILE/etc/motd" /etc/motd
install -D -m 0644 "$PROFILE/etc/issue" /etc/issue
install -D -m 0644 "$PROFILE/etc/environment.d/90-opencomp-theme.conf" /etc/environment.d/90-opencomp-theme.conf
install -D -m 0644 "$PROFILE/etc/xdg/kdeglobals" /etc/xdg/kdeglobals
install -D -m 0644 "$PROFILE/etc/xdg/plasma-org.kde.plasma.desktop-appletsrc" /etc/xdg/plasma-org.kde.plasma.desktop-appletsrc
install -D -m 0644 "$PROFILE/usr/share/color-schemes/OpenComp-Ember.colors" /usr/share/color-schemes/OpenComp-Ember.colors
install -D -m 0644 "$PROFILE/etc/skel/.config/gtk-3.0/settings.ini" /etc/skel/.config/gtk-3.0/settings.ini
install -D -m 0644 "$PROFILE/etc/skel/.config/gtk-4.0/settings.ini" /etc/skel/.config/gtk-4.0/settings.ini
for app in opencomp-installer opencomp-welcome opencomp-driver-assistant opencomp-ocm-manager opencomp-home opencomp-settings opencomp-store opencomp-monitor opencomp-notes opencomp-bridge opencomp-updater; do
  install -D -m 0644 "$PROFILE/usr/share/applications/$app.desktop" "/usr/share/applications/$app.desktop"
done
install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-opencomp-plasma.conf <<'SDDM'
[General]
DisplayServer=wayland
SDDM

cat > /etc/systemd/zram-generator.conf <<'ZRAM'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
ZRAM

install -D -m 0644 "$ROOT_DIR/apps/opencomp_apps.py" /usr/share/opencomp/opencomp_apps.py
install -D -m 0644 "$ROOT_DIR/apps/opencomp_bridge.py" /usr/share/opencomp/opencomp_bridge.py
install -D -m 0644 "$PROFILE/usr/share/mime/packages/opencomp.xml" /usr/share/mime/packages/opencomp.xml
install -D -m 0644 "$PROFILE/usr/share/applications/mimeapps.list" /usr/share/applications/mimeapps.list
update-mime-database /usr/share/mime
update-desktop-database /usr/share/applications
for mime in application/x-ms-dos-executable application/x-msi application/vnd.android.package-archive application/vnd.flatpak.ref application/vnd.appimage application/x-apple-diskimage; do
  xdg-mime default opencomp-bridge.desktop "$mime" || true
done
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-app" /usr/local/bin/opencomp-app
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-bridge" /usr/local/bin/opencomp-bridge
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-updater" /usr/local/bin/opencomp-updater

echo "Building the OCM Rust application..."
(cd "$ROOT_DIR" && cargo build --release -p ocm)
install -D -m 0755 "$ROOT_DIR/target/release/ocm" /usr/bin/ocm
install -D -m 0755 "$ROOT_DIR/scripts/ocm-manager" /usr/local/bin/opencomp-ocm-manager
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-welcome" /usr/local/bin/opencomp-welcome
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-hardware-report" /usr/local/bin/opencomp-hardware-report
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-installer" /usr/local/bin/opencomp-installer
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-driver-assistant" /usr/local/bin/opencomp-driver-assistant

systemctl --root=/ mask systemd-time-wait-sync.service
systemctl --root=/ enable NetworkManager.service systemd-timesyncd.service bluetooth.service cups.service avahi-daemon.service acpid.service sddm.service power-profiles-daemon.service thermald.service fstrim.timer

if [[ -n "${SUDO_USER:-}" && "${SUDO_USER:-root}" != "root" ]] && command -v runuser >/dev/null 2>&1; then
  user_home="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
  if [[ -n "$user_home" && -d "$user_home" ]]; then
    install -d -o "$SUDO_USER" -g "$(id -gn "$SUDO_USER")" "$user_home/.config/gtk-3.0" "$user_home/.config/gtk-4.0"
    install -m 0644 "$PROFILE/home/opencomp/.config/gtk-3.0/settings.ini" "$user_home/.config/gtk-3.0/settings.ini"
    install -m 0644 "$PROFILE/home/opencomp/.config/gtk-4.0/settings.ini" "$user_home/.config/gtk-4.0/settings.ini"
    chown -R "$SUDO_USER:$(id -gn "$SUDO_USER")" "$user_home/.config/gtk-3.0" "$user_home/.config/gtk-4.0"
  fi
fi

gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor 2>/dev/null || true
echo "OpenComp Plasma desktop, Bridge runtimes, and app suite installed. Reboot to enter KDE Plasma."
