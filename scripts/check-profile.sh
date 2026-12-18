#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$0")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch"
PACKAGES="$PROFILE/packages.opencomp.x86_64"
fail() { echo "FAIL: $*" >&2; exit 1; }

for path in "$PROFILE/profiledef.sh" "$PACKAGES" "$ROOT_DIR/scripts/build-iso.sh" \
    "$ROOT_DIR/scripts/ocm-manager" "$ROOT_DIR/scripts/opencomp-welcome" \
    "$PROFILE/airootfs/etc/hostname" "$PROFILE/airootfs/etc/locale.conf" \
    "$PROFILE/airootfs/etc/xdg/kdeglobals" \
    "$PROFILE/airootfs/usr/share/color-schemes/OpenComp-Ember.colors" \
    "$PROFILE/airootfs/usr/share/wallpapers/OpenComp-Ember/metadata.desktop" \
    "$PROFILE/airootfs/usr/share/wallpapers/OpenComp-Ember/contents/images/1920x1080.svg" \
    "$PROFILE/airootfs/usr/share/icons/hicolor/scalable/apps/opencomp.svg"; do
    [[ -f "$path" ]] || fail "missing required file: $path"
done

bash -n "$PROFILE/profiledef.sh" || fail "profile syntax check failed"
bash -n "$ROOT_DIR/scripts/build-iso.sh" || fail "build script syntax check failed"
bash -n "$ROOT_DIR/scripts/ocm-manager" || fail "OCM manager syntax check failed"
bash -n "$ROOT_DIR/scripts/opencomp-welcome" || fail "welcome app syntax check failed"

awk '
    /^[[:space:]]*($|#)/ { next }
    $0 !~ /^[a-z0-9@._+-]+$/ { print "invalid package entry on line " NR ": " $0; bad = 1 }
    seen[$0]++ { print "duplicate package on line " NR ": " $0; bad = 1 }
    END { exit bad }
' "$PACKAGES" || fail "package list validation failed"

grep -q '^iso_name="opencomp-arch"$' "$PROFILE/profiledef.sh" || fail "unexpected ISO name"
for package in plasma-workspace sddm networkmanager kdialog qt6-svg xdg-utils; do
    grep -qx "$package" "$PACKAGES" || fail "required package missing: $package"
done

if command -v cargo >/dev/null 2>&1; then
    (cd "$ROOT_DIR" && cargo fmt --all)
    (cd "$ROOT_DIR" && cargo test --workspace)
    archive="$(mktemp --suffix=.ocm)"
    rm -f "$archive"
    (cd "$ROOT_DIR" && cargo run -p ocm -- pack modules/examples/minimal-desktop "$archive")
    (cd "$ROOT_DIR" && cargo run -p ocm -- validate "$archive")
    rm -f "$archive"
else
    echo "Cargo not installed; skipping OCM tests and archive smoke test."
fi
echo "OpenComp profile checks passed."
