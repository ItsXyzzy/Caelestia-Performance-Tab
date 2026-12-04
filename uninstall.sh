#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-$HOME/.config/quickshell/caelestia}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$TARGET"

for p in "$HERE"/patches/*.patch; do
    if patch -p1 -R --dry-run -s -f < "$p" >/dev/null 2>&1; then
        patch -p1 -R -s < "$p"
        echo "reverted: $(basename "$p")"
    fi
done

(cd "$HERE/files" && find . -type f) | while read -r f; do
    rm -f "$TARGET/$f"
done

echo "Done. Reload the shell."
