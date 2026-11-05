#!/usr/bin/env bash
# Optional: bash ./rollback.sh /home/corposlave/.config/quickshell/corposlave-reactor/backups/v1.3-TIMESTAMP
set -euo pipefail
backup="${1:-}"
root="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/corposlave-reactor"
hypr="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/reactor.lua"
if [[ -z "$backup" || ! -f "$backup/shell.qml" || ! -f "$backup/cava.conf" || ! -f "$backup/reactor.lua" ]]; then
  echo 'Supply a valid v1.3 backup directory printed by install.sh.' >&2
  exit 1
fi
if command -v qs >/dev/null 2>&1; then
  qs kill -p "$root" 2>/dev/null || true
fi
cp "$backup/shell.qml" "$root/shell.qml"
cp "$backup/cava.conf" "$root/cava.conf"
cp "$backup/reactor.lua" "$hypr"
if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null 2>&1 || true
fi
echo 'Restored previous reactor files. Press Super+Alt+V to reopen.'
