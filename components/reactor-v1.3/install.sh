#!/usr/bin/env bash
# Install v1.3 to the existing Corposlave reactor ONLY. No sudo.
set -euo pipefail
if (( EUID == 0 )); then
  echo 'Please run as corposlave, without sudo.' >&2
  exit 1
fi
package="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
root="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/corposlave-reactor"
hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/reactor.lua"
if [[ ! -f "$root/shell.qml" || ! -f "$root/cava.conf" || ! -f "$hypr" ]]; then
  echo 'Existing reactor files not found. Refusing to replace your configuration.' >&2
  exit 1
fi
stamp="$(date +%Y%m%d-%H%M%S)"
backup="$root/backups/v1.3-$stamp"
mkdir -p "$backup"
cp -p "$root/shell.qml" "$root/cava.conf" "$hypr" "$backup/"
echo "Backed up current reactor to: $backup"
# Stops only this standalone Quickshell instance; Wayle is not affected.
if command -v qs >/dev/null 2>&1; then
  qs kill -p "$root" 2>/dev/null || true
fi
# Hide an already-open special workspace to avoid inverted toggle behavior.
if command -v hyprctl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
  if hyprctl monitors -j | jq -e '.[] | select(.specialWorkspace.name == "special:reactor")' >/dev/null 2>&1; then
    hyprctl dispatch 'hl.dsp.workspace.toggle_special("reactor")' >/dev/null 2>&1 || true
  fi
fi
cp -f "$package/shell.qml" "$root/shell.qml"
cp -f "$package/cava.conf" "$root/cava.conf"
# Our v1.2 fixed-size rule overrides the monitor-responsive window dimensions.
# Remove only that exact line; preserve all other Corposlave rules/bindings.
sed -i '/^[[:space:]]*size = {1450, 840},[[:space:]]*$/d' "$hypr"
if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null 2>&1 || true
fi
printf '\nReactor v1.3 files installed. No system packages were changed.\n'
printf 'Press Super+Alt+V to launch.\n'
printf 'To restore the previous version: bash "%s/rollback.sh" "%s"\n' "$package" "$backup"
