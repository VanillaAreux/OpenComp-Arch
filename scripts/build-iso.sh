#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_PROFILE="$ROOT_DIR/profiles/opencomp-arch"
RELENG_PROFILE="${ARCHISO_RELENG_PROFILE:-/usr/share/archiso/configs/releng}"
WORK_DIR="${WORK_DIR:-$ROOT_DIR/.build/work}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"

if [[ "$EUID" -ne 0 ]]; then
    if ! command -v sudo >/dev/null 2>&1; then
        echo "Error: root privileges are required and sudo was not found." >&2
        exit 1
    fi
    exec sudo -E "$0" "$@"
fi

for command_name in mkarchiso awk cp mktemp install; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        echo "Error: required command '$command_name' was not found." >&2
        exit 1
    fi
done

if [[ ! -f "$RELENG_PROFILE/profiledef.sh" || ! -f "$RELENG_PROFILE/packages.x86_64" ]]; then
    echo "Error: Archiso releng profile not found at: $RELENG_PROFILE" >&2
    echo "Install the archiso package or set ARCHISO_RELENG_PROFILE." >&2
    exit 1
fi

if [[ ! -f "$PROJECT_PROFILE/profiledef.sh" || ! -f "$PROJECT_PROFILE/packages.opencomp.x86_64" ]]; then
    echo "Error: OpenComp profile is incomplete: $PROJECT_PROFILE" >&2
    exit 1
fi

mkdir -p "$WORK_DIR" "$OUT_DIR"
TEMP_PROFILE="$(mktemp -d "${TMPDIR:-/tmp}/opencomp-archiso.XXXXXX")"
cleanup() {
    rm -rf -- "$TEMP_PROFILE"
}
trap cleanup EXIT

cp -a "$RELENG_PROFILE/." "$TEMP_PROFILE/"
install -m 0644 "$PROJECT_PROFILE/profiledef.sh" "$TEMP_PROFILE/profiledef.sh"

# Preserve the upstream package set, then append OpenComp packages without duplicates.
cat "$RELENG_PROFILE/packages.x86_64" "$PROJECT_PROFILE/packages.opencomp.x86_64" |
    awk 'NF && !/^#/ && !seen[$0]++ { print }' > "$TEMP_PROFILE/packages.x86_64"

# Overlay only files owned by OpenComp. Existing releng boot assets remain untouched.
if [[ -d "$PROJECT_PROFILE/airootfs" ]]; then
    cp -a "$PROJECT_PROFILE/airootfs/." "$TEMP_PROFILE/airootfs/"
fi

echo "Building OpenComp Arch from Archiso profile: $RELENG_PROFILE"
echo "Working directory: $WORK_DIR"
echo "Output directory:  $OUT_DIR"
mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$TEMP_PROFILE"
echo "Build finished. Check the ISO and checksum files in: $OUT_DIR"
