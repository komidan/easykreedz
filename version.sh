#!/usr/bin/env bash
# version.sh - Update the EasyKreedz project version.

set -Eeuo pipefail

NEW_VERSION="${1:-}"

if [[ -z "$NEW_VERSION" ]]; then
    echo "Usage: ./version.sh <new-version>"
    exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

FILES=(
    "$ROOT_DIR/addons/amxmodx/scripting/include/ekz-api/version.inc"
    "$ROOT_DIR/liblist.gam"
)

for file in "${FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        echo "[FAIL] File not found: $file"
        exit 1
    fi
done

sed -i -E \
    "s/(EKZ_VERSION \")[^\"]+/\1${NEW_VERSION}/" \
    "${FILES[0]}"

sed -i -E \
    "s/^(version \")[^\"]+/\1${NEW_VERSION}/" \
    "${FILES[1]}"

echo "[GOOD] Project version updated to $NEW_VERSION"
