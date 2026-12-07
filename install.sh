#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKGROUND=true
PROCESSES=true
TARGET="$HOME/.config/quickshell/caelestia"

for arg in "$@"; do
    case "$arg" in
        --no-background) BACKGROUND=false ;;
        --no-processes) PROCESSES=false ;;
        -h|--help)
            echo "Usage: ./install.sh [--no-background] [--no-processes] [path/to/caelestia]"
            echo "  --no-background  only record usage history while the Performance tab is open"
            echo "  --no-processes   hide the Overview/Processes toggle and the process list"
            exit 0 ;;
        *) TARGET="$arg" ;;
    esac
done

BACKUP="$TARGET/.performance-tab-backup"

[[ -f "$TARGET/shell.qml" ]] || { echo "No Caelestia install found at $TARGET"; exit 1; }
command -v patch >/dev/null || { echo "patch is required (pacman -S patch)"; exit 1; }

source "$HERE/common.sh"
cd "$TARGET"

conflicts() {
    local p
    for p in "$HERE"/patches/*.patch; do
        applied "$p" || applies "$p" || return 0
    done
    return 1
}

if conflicts; then
    old="$(installed_legacy)"
    if [[ -n "$old" ]]; then
        remove_legacy "$old"
    fi
    if conflicts; then
        echo "Some patches can't be applied, your files differ from what this mod expects."
        echo "Nothing was changed."
        exit 1
    fi
fi

mkdir -p "$BACKUP"
for p in "$HERE"/patches/*.patch; do
    if applied "$p"; then
        echo "already applied: $(basename "$p")"
        continue
    fi
    file="$(target_of "$p")"
    mkdir -p "$BACKUP/$(dirname "$file")"
    cp -n "$file" "$BACKUP/$file"
    run_patch < "$p"
    echo "patched: $file"
done

cp -r "$HERE"/files/. "$TARGET"/

if [[ "$BACKGROUND" == false ]]; then
    sed -i 's/property bool background: true/property bool background: false/' "$TARGET/services/UsageHistory.qml"
    echo "background history: off"
fi

if [[ "$PROCESSES" == false ]]; then
    sed -i 's/property bool enabled: true/property bool enabled: false/' "$TARGET/services/ProcessList.qml"
    echo "processes list: off"
fi

echo "Installed v$(cat "$HERE/VERSION"). Reload the shell to see the changes."
