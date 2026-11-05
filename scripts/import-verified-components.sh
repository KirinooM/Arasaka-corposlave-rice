#!/usr/bin/env bash
# Import the two human-accepted final component source archives into a local clone.
# This script NEVER commits or pushes; review the staged files first.
set -euo pipefail
if [[ "$EUID" -eq 0 ]]; then echo "Run as the normal user, not root." >&2; exit 1; fi
repo="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "$repo" ]]; then echo "Run from inside a local clone of the GitHub repository." >&2; exit 1; fi
src="${1:-$HOME/Downloads}"
a="$src/corposlave-reactor-v1.3.zip"
b="$src/corposlave-lock-scramble-v0.3.zip"
for f in "$a" "$b"; do [[ -f "$f" ]] || { echo "Missing: $f" >&2; exit 1; }; done
for target in "$repo/components/reactor-v1.3" "$repo/components/hyprlock-scramble-v0.3"; do
  [[ ! -e "$target" ]] || { echo "Refusing to overwrite existing: $target" >&2; exit 1; }
done
command -v unzip >/dev/null || { echo "unzip is required." >&2; exit 1; }
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
unzip -q "$a" -d "$tmp"
unzip -q "$b" -d "$tmp"
for req in  "$tmp/corposlave-reactor-v1.3/README.md"  "$tmp/corposlave-reactor-v1.3/install.sh"  "$tmp/corposlave-reactor-v1.3/rollback.sh"  "$tmp/corposlave-reactor-v1.3/cava.conf"  "$tmp/corposlave-reactor-v1.3/shell.qml"  "$tmp/corposlave-lock-scramble-v0.3/TESTING.md"  "$tmp/corposlave-lock-scramble-v0.3/build.sh"  "$tmp/corposlave-lock-scramble-v0.3/apply_scramble.py"
do
 [[ -f "$req" && ! -L "$req" ]] || { echo "Archive unexpected or incomplete: $req" >&2; exit 1; }
done
mkdir -p "$repo/components"
cp -R "$tmp/corposlave-reactor-v1.3" "$repo/components/reactor-v1.3"
cp -R "$tmp/corposlave-lock-scramble-v0.3" "$repo/components/hyprlock-scramble-v0.3"
echo "Source imported locally. Review before committing:"
echo "  git status --short"
echo "  git diff --no-index /dev/null components/reactor-v1.3/shell.qml || true"
echo "The script did NOT commit, push, install, or modify your live desktop."
