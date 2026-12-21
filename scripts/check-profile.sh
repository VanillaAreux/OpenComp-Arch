#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch"
PACKAGES="$PROFILE/packages.opencomp.x86_64"
fail() { echo "FAIL: $*" >&2; exit 1; }
required=(
 "$PROFILE/profiledef.sh" "$PACKAGES" "$ROOT_DIR/scripts/build-iso.sh"
 "$ROOT_DIR/scripts/ocm-manager" "$ROOT_DIR/scripts/opencomp-welcome"
 "$ROOT_DIR/scripts/opencomp-installer" "$ROOT_DIR/scripts/opencomp-installer.py" "$ROOT_DIR/scripts/opencomp-install-engine" "$ROOT_DIR/scripts/opencomp-hardware-report"
 "$ROOT_DIR/scripts/opencomp-driver-assistant" "$ROOT_DIR/scripts/opencomp-app"
 "$ROOT_DIR/scripts/opencomp-bridge" "$ROOT_DIR/scripts/opencomp-updater" "$ROOT_DIR/scripts/opencomp-boot-report"
 "$ROOT_DIR/scripts/install-system.sh" "$ROOT_DIR/apps/opencomp_apps.py"
 "$ROOT_DIR/apps/opencomp_bridge.py" "$ROOT_DIR/assets/branding/opencomp-symbol.svg"
 "$PROFILE/airootfs/usr/share/applications/opencomp-updater.desktop"
 "$PROFILE/airootfs/usr/share/applications/opencomp-installer.desktop"
 "$PROFILE/airootfs/usr/share/applications/opencomp-driver-assistant.desktop"
 "$PROFILE/airootfs/usr/share/applications/opencomp-bridge.desktop"
 "$PROFILE/airootfs/etc/systemd/zram-generator.conf" "$PROFILE/airootfs/etc/systemd/system/opencomp-boot-report.service" "$PROFILE/airootfs/etc/systemd/system/opencomp-graphics-rescue.service" "$PROFILE/airootfs/etc/systemd/system/sddm.service.d/10-opencomp-rescue.conf"
 "$PROFILE/airootfs/etc/xdg/kdeglobals"
 "$PROFILE/airootfs/etc/xdg/plasma-org.kde.plasma.desktop-appletsrc" "$PROFILE/airootfs/etc/sddm.conf.d/opencomp-autologin.conf"
)
for path in "${required[@]}"; do [[ -f "$path" ]] || fail "missing required file: $path"; done
for script in "$ROOT_DIR/scripts/"* "$PROFILE/profiledef.sh"; do
 [[ -f "$script" ]] || continue
 case "$script" in */opencomp-install-engine) ;; *ocm|*.sh|*/opencomp-app|*/opencomp-bridge|*/opencomp-updater|*/opencomp-welcome|*/opencomp-installer|*/opencomp-driver-assistant|*/opencomp-hardware-report) bash -n "$script" || fail "shell syntax failed: $script";; esac
done
awk '/^[[:space:]]*($|#)/ { next } $0 !~ /^[a-z0-9@._+-]+$/ { print "invalid package entry on line " NR ": " $0; bad=1 } seen[$0]++ { print "duplicate package on line " NR ": " $0; bad=1 } END { exit bad }' "$PACKAGES" || fail "package list validation failed"
grep -q '^iso_name="opencomp-arch"$' "$PROFILE/profiledef.sh" || fail "unexpected ISO name"
[[ -f "$PROFILE/airootfs/etc/sudoers.d/10-opencomp-live" ]] || fail "live sudoers rule is missing"
grep -qx "opencomp ALL=(ALL:ALL) NOPASSWD: ALL" "$PROFILE/airootfs/etc/sudoers.d/10-opencomp-live" || fail "live opencomp user does not have passwordless sudo"
grep -Fq '["/etc/sudoers.d/10-opencomp-live"]="0:0:440"' "$PROFILE/profiledef.sh" || fail "live sudoers permissions are not declared in profile"
for package in plasma-meta plasma-workspace plasma-desktop kwin plasma-nm plasma-pa powerdevil bluedevil konsole dolphin sddm networkmanager xdg-desktop-portal-kde kdialog qt6-svg xdg-utils arch-install-scripts python-pyqt6 grub os-prober efibootmgr parted pciutils zram-generator python tk wine winetricks flatpak mesa-utils vulkan-tools libva-utils; do grep -qx "$package" "$PACKAGES" || fail "required package missing: $package"; done
for forbidden in niri waybar swaybg mako; do ! grep -qx "$forbidden" "$PACKAGES" || fail "Niri component remains in package list: $forbidden"; done
if find "$PROFILE/airootfs" -iname '*niri*' -o -iname '*waybar*' | grep -q .; then fail "Niri/Waybar configuration remains in live filesystem"; fi
grep -q 'opencomp-installer.py' "$ROOT_DIR/scripts/opencomp-installer" || fail "launcher does not start graphical installer"
grep -q 'alongside' "$ROOT_DIR/scripts/opencomp-install-engine" || fail "dual-boot free-space flow is missing"
grep -q 'mkfs.ext4' "$ROOT_DIR/scripts/opencomp-install-engine" || fail "installer does not create a Linux filesystem"
grep -q 'GRUB_DISABLE_OS_PROBER=false' "$ROOT_DIR/scripts/opencomp-install-engine" || fail "Windows boot detection is not enabled"
grep -q 'installer-source' "$ROOT_DIR/scripts/build-iso.sh" || fail "complete installer payload is not bundled in the ISO"
grep -q 'OPENCOMP_INSTALL_IN_CHROOT' "$ROOT_DIR/scripts/install-system.sh" || fail "system setup cannot run inside the target chroot"
grep -q 'PKGS+=(nvidia-open nvidia-prime nvidia-settings)' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "optional NVIDIA driver recommendation missing"
grep -q 'opencomp-updater' "$ROOT_DIR/scripts/build-iso.sh" || fail "updater is not bundled in ISO"
grep -q 'opencomp-boot-report' "$ROOT_DIR/scripts/build-iso.sh" || fail "boot report is not bundled in ISO"
grep -q 'getty@tty3.service' "$ROOT_DIR/scripts/build-iso.sh" || fail "rescue TTY is not enabled"
grep -q 'opencomp-updater' "$ROOT_DIR/scripts/install-system.sh" || fail "updater is not installed on target systems"
grep -q 'updater)' "$ROOT_DIR/scripts/opencomp-welcome" || fail "updater is missing from welcome menu"
grep -q 'plasma-meta' "$ROOT_DIR/scripts/install-system.sh" || fail "Plasma is not installed on target systems"
grep -q 'DisplayServer=wayland' "$ROOT_DIR/scripts/install-system.sh" || fail "Plasma Wayland is not configured"
grep -q 'plasma-meta' "$ROOT_DIR/scripts/opencomp-updater" || fail "updater does not install Plasma"
python3 -c "from pathlib import Path; [compile(p.read_text(), str(p), 'exec') for p in (Path('$ROOT_DIR/apps/opencomp_apps.py'), Path('$ROOT_DIR/apps/opencomp_bridge.py'))]" || fail "Python syntax check failed"
grep -q 'Plasma' "$ROOT_DIR/scripts/opencomp-welcome" || fail "welcome screen does not identify Plasma"
grep -qx "Session=plasma.desktop" "$PROFILE/airootfs/etc/sddm.conf.d/opencomp-autologin.conf" || fail "live SDDM autologin does not use the current Arch Plasma Wayland session name"
grep -qx "DisplayServer=wayland" "$PROFILE/airootfs/etc/sddm.conf.d/opencomp-autologin.conf" || fail "live SDDM greeter is not configured for Wayland"
grep -Fq "ExecStart=-/usr/local/bin/opencomp-boot-report" "$PROFILE/airootfs/etc/systemd/system/opencomp-boot-report.service" || fail "boot diagnostics must not block the live desktop"
python3 -c "from pathlib import Path; [compile(p.read_text(), str(p), 'exec') for p in (Path('$ROOT_DIR/scripts/opencomp-installer.py'), Path('$ROOT_DIR/scripts/opencomp-install-engine'))]" || fail "installer Python syntax check failed"
echo "OpenComp graphical installer profile checks passed."
