#!/usr/bin/env bash
set -euo pipefail

BACKGROUND=true
TARGET="$HOME/.config/quickshell/caelestia"

for arg in "$@"; do
    case "$arg" in
        --no-background) BACKGROUND=false ;;
        -h|--help)
            echo "Usage: ./install.sh [--no-background] [path/to/caelestia]"
            echo "  --no-background  only record usage history while the Performance tab is open"
            exit 0 ;;
        *) TARGET="$arg" ;;
    esac
done
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$TARGET/.performance-tab-backup"

[[ -f "$TARGET/shell.qml" ]] || { echo "No Caelestia install found at $TARGET"; exit 1; }
command -v patch >/dev/null || { echo "patch is required (pacman -S patch)"; exit 1; }

cd "$TARGET"

pending=()
for p in "$HERE"/patches/*.patch; do
    name="$(basename "$p")"
    if patch -p1 -R --dry-run -s -f < "$p" >/dev/null 2>&1; then
        echo "already applied: $name"
    elif patch -p1 --dry-run -s -f < "$p" >/dev/null 2>&1; then
        pending+=("$p")
    else
        echo "can't apply $name, your files differ from what this mod expects."
        echo "Nothing was changed."
        exit 1
    fi
done

mkdir -p "$BACKUP"
for p in "${pending[@]}"; do
    file="$(sed -n 's|^+++ b/||p' "$p" | head -n1)"
    mkdir -p "$BACKUP/$(dirname "$file")"
    cp -n "$file" "$BACKUP/$file"
    patch -p1 -s < "$p"
    echo "patched: $file"
done

cp -r "$HERE"/files/. "$TARGET"/

if [[ "$BACKGROUND" == false ]]; then
    sed -i 's/property bool background: true/property bool background: false/' "$TARGET/services/UsageHistory.qml"
    echo "background history: off"
fi
echo "Done. Reload the shell to see the changes."
