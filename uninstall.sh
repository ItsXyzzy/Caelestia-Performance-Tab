#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$HOME/.config/quickshell/caelestia}"

source "$HERE/common.sh"
cd "$TARGET"

if current_installed; then
    for p in "$HERE"/patches/*.patch; do
        run_patch -R < "$p"
        echo "reverted: $(basename "$p")"
    done
else
    old="$(installed_legacy)"
    if [[ -n "$old" ]]; then
        remove_legacy "$old"
    else
        echo "No installed version of this mod found, removing added files only."
    fi
fi

(cd "$HERE/files" && find . -type f) | while read -r f; do
    rm -f "$TARGET/$f"
done

echo "Done. Reload the shell."
