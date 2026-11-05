#!/usr/bin/env bash
# Build a separate experimental user-local hyprlock binary. DOES NOT ACTIVATE IT.
set -euo pipefail
if (( EUID == 0 )); then echo 'Run as corposlave, without sudo.' >&2; exit 1; fi
for cmd in git cmake pkg-config c++; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing build tool: $cmd. No changes made. Send this output so we can plan the dependency setup." >&2
        exit 1
    fi
done
if ! command -v hyprlock >/dev/null 2>&1; then
    echo 'System hyprlock not found; refusing to proceed.' >&2; exit 1
fi
version="$(hyprlock --version 2>&1 | sed -nE 's/.*[vV]([0-9]+\.[0-9]+\.[0-9]+).*/\1/p' | head -1)"
if [[ "$version" != '0.9.7' ]]; then
    printf 'System hyprlock version is %s. This patch is based on v0.9.7; no changes made.\n' "${version:-unknown}" >&2
    exit 1
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${XDG_CACHE_HOME:-$HOME/.cache}/corposlave-hyprlock-scramble-v0.3"
DST="$HOME/.local/opt/corposlave-hyprlock"
mkdir -p "$WORK" "$DST"
if [[ -e "$WORK/source" ]]; then
    echo "A source checkout already exists at $WORK/source; refusing to overwrite it." >&2
    echo "Move it aside if you want to rebuild from scratch." >&2
    exit 1
fi
printf '\nFetching official hyprwm/hyprlock v0.9.7 source...\n'
git clone --depth 1 --branch v0.9.7 https://github.com/hyprwm/hyprlock.git "$WORK/source"
python3 "$ROOT/apply_scramble.py" "$WORK/source"
printf '\nBuilding experimental user-local binary (not replacing /usr/bin/hyprlock)...\n'
cmake -S "$WORK/source" -B "$WORK/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "$WORK/build" -j 2 --target hyprlock
install -m 755 "$WORK/build/hyprlock" "$DST/hyprlock"
printf '\nBUILD COMPLETE: %s\n' "$DST/hyprlock"
"$DST/hyprlock" --version
cat <<'EOS'

Nothing has been activated. The existing lock shortcut and hypridle still use
system Hyprlock. Read TESTING.md before testing this experimental lock binary.
EOS
