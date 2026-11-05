#!/usr/bin/env bash
# Small, allowlisted local capture for manual review. No uploads or commits.
set -euo pipefail
if [[ "${EUID}" -eq 0 ]]; then echo "Run as your normal work user, not root." >&2; exit 1; fi
umask 077
stamp="$(date +%Y%m%d-%H%M%S)"
out="$HOME/Downloads/corposlave-config-review-$stamp"
[[ ! -e "$out" ]] || { echo "Destination exists: $out" >&2; exit 1; }
mkdir -p "$out/files"
copied=0
copy_known() {
  local rel="$1" src="$HOME/$1"
  if [[ -f "$src" && ! -L "$src" ]]; then
    mkdir -p "$out/files/$(dirname "$rel")"
    cp -p -- "$src" "$out/files/$rel"
    printf '%s\n' "$rel" >> "$out/COPIED_FILES.txt"
    copied=$((copied+1))
  fi
}
# Known individual configuration files only. No recursive browser or theme copying.
while IFS= read -r rel; do
  [[ -z "$rel" || "$rel" == \#* ]] && continue
  copy_known "$rel"
done <<'ALLOWLIST'
.config/hypr/hyprland.lua
.config/hypr/reactor.lua
.config/hypr/hyprlock.conf
.config/hypr/hypridle.conf
.config/hypr/hyprpaper.conf
.config/hypr/hyprsunset.conf
.config/wayle/config.json
.config/wayle/config.toml
.config/wayle/style.css
.config/wayle/custom.css
.config/quickshell/shell.qml
.config/quickshell/corposlave-reactor/shell.qml
.config/quickshell/corposlave-reactor/cava.conf
.config/kitty/kitty.conf
.config/kitty/arasaka.conf
.config/rofi/config.rasi
.config/swayosd/config.toml
.local/bin/arasaka-lock
.local/bin/corposlave-reactor-toggle
.local/bin/arasaka-keyfx
ALLOWLIST
{
  echo "Capture date: $(date --iso-8601=seconds)"
  echo "Kernel: $(uname -r)"
  sed -n 's/^PRETTY_NAME=//p' /etc/os-release | tr -d '"'
  for app in hyprctl hyprlock qs cava; do
    if command -v "$app" >/dev/null 2>&1; then
      printf '%s: %s\n' "$app" "$(command -v "$app")"
    fi
  done
  hyprctl version 2>/dev/null | head -12 || true
  hyprlock --version 2>/dev/null | head -4 || true
} > "$out/HOST_VERSION.txt"
cat > "$out/REVIEW_FIRST.txt" <<'NOTE'
NO UPLOAD HAS OCCURRED. Review every staged file manually before committing:
- Credentials, service URLs, browser data, work/customer info or private paths
- Unlicensed sound, video, artwork and font assets (not collected here)
- Scripts with unexpected downloads, privileges or logging
Use scripts/inventory-workstation.sh to find additional config sources;
do not copy a whole ~/.config or ~/.local/share directory into GitHub.
NOTE
printf 'Staged %s reviewed-candidate files at: %s\n' "$copied" "$out"
echo "No changes were made to running applications or configuration."
