#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch"; PACKAGES="$PROFILE/packages.opencomp.x86_64"
fail() { echo "FAIL: $*" >&2; exit 1; }
for path in "$PROFILE/profiledef.sh" "$PACKAGES" "$ROOT_DIR/scripts/build-iso.sh" "$ROOT_DIR/scripts/ocm-manager" "$ROOT_DIR/scripts/opencomp-welcome" "$ROOT_DIR/scripts/opencomp-installer" "$ROOT_DIR/scripts/opencomp-hardware-report" "$ROOT_DIR/scripts/opencomp-driver-assistant" "$ROOT_DIR/scripts/opencomp-app" "$ROOT_DIR/scripts/opencomp-bridge" "$ROOT_DIR/scripts/install-system.sh" "$ROOT_DIR/apps/opencomp_apps.py" "$ROOT_DIR/apps/opencomp_bridge.py" "$ROOT_DIR/assets/branding/opencomp-symbol.svg" "$PROFILE/airootfs/etc/hostname" "$PROFILE/airootfs/etc/locale.conf" "$PROFILE/airootfs/etc/xdg/kdeglobals" "$PROFILE/airootfs/usr/share/color-schemes/OpenComp-Ember.colors" "$PROFILE/airootfs/usr/share/wallpapers/OpenComp-Ember/metadata.desktop" "$PROFILE/airootfs/usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg" "$PROFILE/airootfs/usr/share/icons/hicolor/scalable/apps/opencomp.svg" "$PROFILE/airootfs/usr/share/applications/opencomp-installer.desktop" "$PROFILE/airootfs/usr/share/applications/opencomp-driver-assistant.desktop" "$PROFILE/airootfs/usr/share/applications/opencomp-bridge.desktop" "$PROFILE/airootfs/etc/systemd/zram-generator.conf"; do [[ -f "$path" ]] || fail "missing required file: $path"; done
for script in "$PROFILE/profiledef.sh" "$ROOT_DIR/scripts/build-iso.sh" "$ROOT_DIR/scripts/check-profile.sh" "$ROOT_DIR/scripts/ocm-manager" "$ROOT_DIR/scripts/opencomp-welcome" "$ROOT_DIR/scripts/opencomp-installer" "$ROOT_DIR/scripts/opencomp-hardware-report" "$ROOT_DIR/scripts/opencomp-driver-assistant" "$ROOT_DIR/scripts/opencomp-app" "$ROOT_DIR/scripts/opencomp-bridge" "$ROOT_DIR/scripts/install-system.sh"; do bash -n "$script" || fail "shell syntax check failed: $script"; done
awk '/^[[:space:]]*($|#)/ { next } $0 !~ /^[a-z0-9@._+-]+$/ { print "invalid package entry on line " NR ": " $0; bad = 1 } seen[$0]++ { print "duplicate package on line " NR ": " $0; bad = 1 } END { exit bad }' "$PACKAGES" || fail "package list validation failed"
grep -q '^iso_name="opencomp-arch"for package in niri waybar fuzzel foot sddm networkmanager xdg-desktop-portal-gnome xwayland-satellite gnome-keyring kdialog qt6-svg xdg-utils archinstall pciutils zram-generator python tk wine winetricks flatpak; do grep -qx "$package" "$PACKAGES" || fail "required package missing: $package"; done
grep -q '4194304' "$ROOT_DIR/scripts/opencomp-installer" || fail "4 GiB memory floor missing"
grep -q 'linux-firmware' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "firmware path missing"
grep -q 'nvidia-open' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "NVIDIA recommendation missing"
grep -q 'opencomp-driver-assistant' "$ROOT_DIR/scripts/opencomp-welcome" || fail "driver assistant missing from welcome menu"
python3 -c "from pathlib import Path; [compile(p.read_text(), str(p), 'exec') for p in (Path('$ROOT_DIR/apps/opencomp_apps.py'), Path('$ROOT_DIR/apps/opencomp_bridge.py'))]" || fail "OpenComp app syntax check failed"
python3 -c "import json; from pathlib import Path; json.loads(Path('$PROFILE/airootfs/home/opencomp/.config/waybar/config.jsonc').read_text())" || fail "Waybar configuration is not valid JSON"
for binding in 'Mod+Shift+Space' 'Mod+Comma' 'Mod+N' 'Mod+M' 'Mod+Shift+B'; do grep -Fq "$binding" "$PROFILE/airootfs/home/opencomp/.config/niri/config.kdl" || fail "missing OpenComp shortcut: $binding"; done
for app in home settings store monitor notes; do grep -q "opencomp-app $app" "$PROFILE/airootfs/usr/share/applications/opencomp-$app.desktop" || fail "missing OpenComp $app launcher"; done
grep -q 'opencomp-bridge' "$PROFILE/airootfs/usr/share/applications/opencomp-bridge.desktop" || fail "missing Bridge launcher"
for app in home settings store monitor notes; do grep -q "$app)" "$ROOT_DIR/scripts/opencomp-welcome" || fail "missing $app route in welcome"; done
grep -q '<svg' "$ROOT_DIR/assets/branding/opencomp-symbol.svg" || fail "brand symbol is not SVG"
if command -v cargo >/dev/null 2>&1; then (cd "$ROOT_DIR" && cargo fmt --all && cargo test --workspace); archive="$(mktemp --suffix=.ocm)"; rm -f "$archive"; (cd "$ROOT_DIR" && cargo run -p ocm -- pack modules/examples/minimal-desktop "$archive" && cargo run -p ocm -- validate "$archive"); rm -f "$archive"; else echo "Cargo not installed; skipping OCM tests."; fi
echo "OpenComp profile checks passed."
 "$PROFILE/profiledef.sh" || fail "unexpected ISO name"
grep -q '^Session=niri.desktopfor package in niri waybar fuzzel foot sddm networkmanager xdg-desktop-portal-gnome xwayland-satellite gnome-keyring kdialog qt6-svg xdg-utils archinstall pciutils zram-generator python tk wine winetricks flatpak; do grep -qx "$package" "$PACKAGES" || fail "required package missing: $package"; done
grep -q '4194304' "$ROOT_DIR/scripts/opencomp-installer" || fail "4 GiB memory floor missing"
grep -q 'linux-firmware' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "firmware path missing"
grep -q 'nvidia-open' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "NVIDIA recommendation missing"
grep -q 'opencomp-driver-assistant' "$ROOT_DIR/scripts/opencomp-welcome" || fail "driver assistant missing from welcome menu"
python3 -c "from pathlib import Path; [compile(p.read_text(), str(p), 'exec') for p in (Path('$ROOT_DIR/apps/opencomp_apps.py'), Path('$ROOT_DIR/apps/opencomp_bridge.py'))]" || fail "OpenComp app syntax check failed"
python3 -c "import json; from pathlib import Path; json.loads(Path('$PROFILE/airootfs/home/opencomp/.config/waybar/config.jsonc').read_text())" || fail "Waybar configuration is not valid JSON"
for binding in 'Mod+Shift+Space' 'Mod+Comma' 'Mod+N' 'Mod+M' 'Mod+Shift+B'; do grep -Fq "$binding" "$PROFILE/airootfs/home/opencomp/.config/niri/config.kdl" || fail "missing OpenComp shortcut: $binding"; done
for app in home settings store monitor notes; do grep -q "opencomp-app $app" "$PROFILE/airootfs/usr/share/applications/opencomp-$app.desktop" || fail "missing OpenComp $app launcher"; done
grep -q 'opencomp-bridge' "$PROFILE/airootfs/usr/share/applications/opencomp-bridge.desktop" || fail "missing Bridge launcher"
for app in home settings store monitor notes; do grep -q "$app)" "$ROOT_DIR/scripts/opencomp-welcome" || fail "missing $app route in welcome"; done
grep -q '<svg' "$ROOT_DIR/assets/branding/opencomp-symbol.svg" || fail "brand symbol is not SVG"
if command -v cargo >/dev/null 2>&1; then (cd "$ROOT_DIR" && cargo fmt --all && cargo test --workspace); archive="$(mktemp --suffix=.ocm)"; rm -f "$archive"; (cd "$ROOT_DIR" && cargo run -p ocm -- pack modules/examples/minimal-desktop "$archive" && cargo run -p ocm -- validate "$archive"); rm -f "$archive"; else echo "Cargo not installed; skipping OCM tests."; fi
echo "OpenComp profile checks passed."
 "$PROFILE/airootfs/etc/sddm.conf.d/opencomp-autologin.conf" || fail "SDDM is not configured to start the Niri session"
grep -q 'graphical.target' "$ROOT_DIR/scripts/build-iso.sh" || fail "graphical boot target is not explicitly enabled"
grep -q 'sddm.service' "$ROOT_DIR/scripts/build-iso.sh" || fail "SDDM service is not explicitly enabled"
for package in niri waybar fuzzel foot sddm networkmanager xdg-desktop-portal-gnome xwayland-satellite gnome-keyring kdialog qt6-svg xdg-utils archinstall pciutils zram-generator python tk wine winetricks flatpak; do grep -qx "$package" "$PACKAGES" || fail "required package missing: $package"; done
grep -q '4194304' "$ROOT_DIR/scripts/opencomp-installer" || fail "4 GiB memory floor missing"
grep -q 'linux-firmware' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "firmware path missing"
grep -q 'nvidia-open' "$ROOT_DIR/scripts/opencomp-driver-assistant" || fail "NVIDIA recommendation missing"
grep -q 'opencomp-driver-assistant' "$ROOT_DIR/scripts/opencomp-welcome" || fail "driver assistant missing from welcome menu"
python3 -c "from pathlib import Path; [compile(p.read_text(), str(p), 'exec') for p in (Path('$ROOT_DIR/apps/opencomp_apps.py'), Path('$ROOT_DIR/apps/opencomp_bridge.py'))]" || fail "OpenComp app syntax check failed"
python3 -c "import json; from pathlib import Path; json.loads(Path('$PROFILE/airootfs/home/opencomp/.config/waybar/config.jsonc').read_text())" || fail "Waybar configuration is not valid JSON"
for binding in 'Mod+Shift+Space' 'Mod+Comma' 'Mod+N' 'Mod+M' 'Mod+Shift+B'; do grep -Fq "$binding" "$PROFILE/airootfs/home/opencomp/.config/niri/config.kdl" || fail "missing OpenComp shortcut: $binding"; done
for app in home settings store monitor notes; do grep -q "opencomp-app $app" "$PROFILE/airootfs/usr/share/applications/opencomp-$app.desktop" || fail "missing OpenComp $app launcher"; done
grep -q 'opencomp-bridge' "$PROFILE/airootfs/usr/share/applications/opencomp-bridge.desktop" || fail "missing Bridge launcher"
for app in home settings store monitor notes; do grep -q "$app)" "$ROOT_DIR/scripts/opencomp-welcome" || fail "missing $app route in welcome"; done
grep -q '<svg' "$ROOT_DIR/assets/branding/opencomp-symbol.svg" || fail "brand symbol is not SVG"
if command -v cargo >/dev/null 2>&1; then (cd "$ROOT_DIR" && cargo fmt --all && cargo test --workspace); archive="$(mktemp --suffix=.ocm)"; rm -f "$archive"; (cd "$ROOT_DIR" && cargo run -p ocm -- pack modules/examples/minimal-desktop "$archive" && cargo run -p ocm -- validate "$archive"); rm -f "$archive"; else echo "Cargo not installed; skipping OCM tests."; fi
echo "OpenComp profile checks passed."
