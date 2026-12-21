#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROJECT_PROFILE="$ROOT_DIR/profiles/opencomp-arch"
RELENG_PROFILE="/usr/share/archiso/configs/releng"
if printenv ARCHISO_RELENG_PROFILE >/dev/null 2>&1; then RELENG_PROFILE="$(printenv ARCHISO_RELENG_PROFILE)"; fi
WORK_DIR="$ROOT_DIR/.build/work"; OUT_DIR="$ROOT_DIR/out"
if [[ "$EUID" -ne 0 ]]; then command -v sudo >/dev/null 2>&1 || { echo "Error: root privileges and sudo are required." >&2; exit 1; }; exec sudo -E "$0" "$@"; fi
for command_name in mkarchiso awk cp mktemp install cargo; do command -v "$command_name" >/dev/null 2>&1 || { echo "Error: required command '$command_name' was not found. Install archiso and rust." >&2; exit 1; }; done
[[ -f "$RELENG_PROFILE/profiledef.sh" && -f "$RELENG_PROFILE/packages.x86_64" ]] || { echo "Error: Archiso releng profile not found at $RELENG_PROFILE" >&2; exit 1; }
[[ -f "$PROJECT_PROFILE/profiledef.sh" && -f "$PROJECT_PROFILE/packages.opencomp.x86_64" ]] || { echo "Error: OpenComp profile is incomplete." >&2; exit 1; }
mkdir -p "$WORK_DIR" "$OUT_DIR"; TEMP_PROFILE="$(mktemp -d)"; trap 'rm -rf -- "$TEMP_PROFILE"' EXIT
echo "Building OpenComp Rust tools..."; (cd "$ROOT_DIR" && cargo build --release --workspace)
[[ -x "$ROOT_DIR/target/release/ocm" ]] || { echo "Error: OCM engine was not built." >&2; exit 1; }
cp -a "$RELENG_PROFILE/." "$TEMP_PROFILE/"; install -m 0644 "$PROJECT_PROFILE/profiledef.sh" "$TEMP_PROFILE/profiledef.sh"
# Some USB controllers enumerate Rufus-written Arch ISO media after the initramfs
# starts waiting for the ISO9660 device UUID. Give USB storage time to appear
# on both UEFI systemd-boot and legacy BIOS syslinux paths.
BOOT_ENTRY_COUNT=0
while IFS= read -r -d '' boot_entry; do
  sed -i -E '/^[[:space:]]*(options|APPEND)[[:space:]]/ { /(^|[[:space:]])rootdelay=/! s/$/ rootdelay=10/; }' "$boot_entry"
  BOOT_ENTRY_COUNT=$((BOOT_ENTRY_COUNT + 1))
done < <(find "$TEMP_PROFILE" -type f \( -path '*/syslinux/*' -o -path '*/loader/entries/*' \) \( -name '*.cfg' -o -name '*.conf' \) -print0)
if [[ "$BOOT_ENTRY_COUNT" -eq 0 ]]; then
  echo "Error: no Archiso BIOS/UEFI boot entries were found to apply the USB startup delay." >&2
  exit 1
fi
echo "Applied a 10-second USB device discovery delay to $BOOT_ENTRY_COUNT boot configuration file(s)."
# Wine is provided by Arch multilib; enable that repository in the ISO build profile.
sed -i '/^#\[multilib\]/,/^#Include/s/^#//' "$TEMP_PROFILE/pacman.conf"
cat "$RELENG_PROFILE/packages.x86_64" "$PROJECT_PROFILE/packages.opencomp.x86_64" | awk 'NF && !/^#/ && !seen[$0]++ { print }' > "$TEMP_PROFILE/packages.x86_64"
cp -a "$PROJECT_PROFILE/airootfs/." "$TEMP_PROFILE/airootfs/"
# Ship the complete installer payload so the live installer can configure the
# freshly installed target system without requiring a manual clone/setup step.
install -d "$TEMP_PROFILE/airootfs/usr/share/opencomp/installer-source"
cp -a "$ROOT_DIR/assets" "$ROOT_DIR/profiles" "$ROOT_DIR/apps" "$ROOT_DIR/scripts" "$ROOT_DIR/tools" "$ROOT_DIR/Cargo.toml" "$TEMP_PROFILE/airootfs/usr/share/opencomp/installer-source/"
# The airootfs overlay is copied before pacstrap installs packages. The
# shared-mime-info and desktop-file-utils package hooks register these files
# after installation, so do not run their tools inside the pre-package overlay.
# Make the live graphical session the actual boot target. Do not rely on
# an upstream Archiso default, which can leave the machine at a text-only
# target after kernel initialization and look like a frozen black screen.
install -d "$TEMP_PROFILE/airootfs/etc/systemd/system/graphical.target.wants"
install -d "$TEMP_PROFILE/airootfs/etc/systemd/system/multi-user.target.wants" "$TEMP_PROFILE/airootfs/etc/systemd/system/sddm.service.d"
ln -sfn /usr/lib/systemd/system/graphical.target "$TEMP_PROFILE/airootfs/etc/systemd/system/default.target"
ln -sfn /usr/lib/systemd/system/sddm.service "$TEMP_PROFILE/airootfs/etc/systemd/system/graphical.target.wants/sddm.service"
ln -sfn /usr/lib/systemd/system/NetworkManager.service "$TEMP_PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sfn /usr/lib/systemd/system/getty@.service "$TEMP_PROFILE/airootfs/etc/systemd/system/getty@tty3.service"
ln -sfn /usr/lib/systemd/system/opencomp-boot-report.service "$TEMP_PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/opencomp-boot-report.service"
# Never block boot waiting for NTP before the user can connect to Wi-Fi.
ln -sfn /dev/null "$TEMP_PROFILE/airootfs/etc/systemd/system/systemd-time-wait-sync.service"
ln -sfn /usr/lib/systemd/system/systemd-timesyncd.service "$TEMP_PROFILE/airootfs/etc/systemd/system/multi-user.target.wants/systemd-timesyncd.service"
install -D -m 0755 "$ROOT_DIR/target/release/ocm" "$TEMP_PROFILE/airootfs/usr/bin/ocm"
install -D -m 0755 "$ROOT_DIR/scripts/ocm-manager" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-ocm-manager"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-welcome" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-welcome"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-installer" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-installer"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-install-engine" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-install-engine"
install -D -m 0644 "$ROOT_DIR/scripts/opencomp-installer.py" "$TEMP_PROFILE/airootfs/usr/local/share/opencomp/installer/opencomp-installer.py"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-hardware-report" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-hardware-report"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-driver-assistant" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-driver-assistant"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-app" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-app"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-bridge" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-bridge"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-updater" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-updater"
install -D -m 0755 "$ROOT_DIR/scripts/opencomp-boot-report" "$TEMP_PROFILE/airootfs/usr/local/bin/opencomp-boot-report"
install -D -m 0644 "$ROOT_DIR/apps/opencomp_apps.py" "$TEMP_PROFILE/airootfs/usr/share/opencomp/opencomp_apps.py"
install -D -m 0644 "$ROOT_DIR/apps/opencomp_bridge.py" "$TEMP_PROFILE/airootfs/usr/share/opencomp/opencomp_bridge.py"
install -D -m 0644 "$ROOT_DIR/scripts/install-system.sh" "$TEMP_PROFILE/airootfs/usr/share/opencomp/install-system.sh"
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" "$TEMP_PROFILE/airootfs/usr/share/icons/hicolor/scalable/apps/opencomp.svg"
install -D -m 0644 "$ROOT_DIR/assets/branding/opencomp-symbol.svg" "$TEMP_PROFILE/airootfs/usr/share/pixmaps/opencomp.svg"
echo "Building OpenComp Arch from Archiso profile: $RELENG_PROFILE"; mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$TEMP_PROFILE"
echo "Build finished. Check ISO and checksum files in $OUT_DIR"
