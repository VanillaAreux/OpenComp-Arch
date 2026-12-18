#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="$ROOT_DIR/profiles/opencomp-arch"
PACKAGES="$PROFILE/packages.opencomp.x86_64"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

for path in "$PROFILE/profiledef.sh" "$PACKAGES" "$ROOT_DIR/scripts/build-iso.sh"     "$PROFILE/airootfs/etc/hostname" "$PROFILE/airootfs/etc/locale.conf"; do
    [[ -f "$path" ]] || fail "missing required file: $path"
done

bash -n "$PROFILE/profiledef.sh" || fail "profile shell syntax check failed"
bash -n "$ROOT_DIR/scripts/build-iso.sh" || fail "build script shell syntax check failed"

awk '
    /^[[:space:]]*($|#)/ { next }
    $0 !~ /^[a-z0-9@._+-]+$/ { print "invalid package entry on line " NR ": " $0; bad = 1 }
    seen[$0]++ { print "duplicate package on line " NR ": " $0; bad = 1 }
    END { exit bad }
' "$PACKAGES" || fail "package list validation failed"

grep -q '^iso_name="opencomp-arch"$' "$PROFILE/profiledef.sh" || fail "unexpected ISO name"
grep -q '^plasma-workspace$' "$PACKAGES" || fail "Plasma workspace package is missing"
grep -q '^sddm$' "$PACKAGES" || fail "SDDM package is missing"
grep -q '^networkmanager$' "$PACKAGES" || fail "NetworkManager package is missing"

if command -v cargo >/dev/null 2>&1; then
    (cd "$ROOT_DIR" && cargo test --workspace)
else
    echo "Cargo not installed; skipping OCM tests."
fi

echo "OpenComp profile checks passed."
