# Shared helpers for install.sh and uninstall.sh

run_patch() { patch -p1 -s -f --fuzz=0 --no-backup-if-mismatch "$@"; }
applied() { run_patch -R --dry-run < "$1" >/dev/null 2>&1; }
applies() { run_patch --dry-run < "$1" >/dev/null 2>&1; }
current_installed() {
    local p
    for p in "$HERE"/patches/*.patch; do
        applied "$p" || return 1
    done
}
target_of() { sed -n 's|^+++ b/||p' "$1" | head -n1; }

# Prints the newest legacy version whose patches are all applied, if any
installed_legacy() {
    local dir p ok
    for dir in $(ls -d "$HERE"/legacy/*/ 2>/dev/null | sort -rV); do
        ok=true
        for p in "$dir"patches/*.patch; do
            applied "$p" || { ok=false; break; }
        done
        $ok && { basename "$dir"; return 0; }
    done
    return 0
}

remove_legacy() {
    local v="$1" p
    for p in "$HERE"/legacy/"$v"/patches/*.patch; do
        run_patch -R < "$p"
    done
    while read -r f; do
        rm -f "$TARGET/$f"
    done < "$HERE/legacy/$v/files.txt"
    echo "removed old version: $v"
}
