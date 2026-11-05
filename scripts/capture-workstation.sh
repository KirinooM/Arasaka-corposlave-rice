#!/usr/bin/env bash
# CORPOSLAVE // ARASAKA WORKSTATION — LOCAL-ONLY FINAL CONFIG CAPTURE
# Inventory-guided and allowlisted. Does not install, modify live config,
# invoke Git, perform network requests, or collect proprietary keyboard audio.
set -euo pipefail

if (( EUID == 0 )); then
  echo "Refusing to run as root. Use the corposlave account." >&2
  exit 1
fi

umask 077
stamp="$(date +%Y%m%d-%H%M%S)"
out="$HOME/Downloads/corposlave-config-review-$stamp"
[[ ! -e "$out" ]] || { echo "Destination already exists: $out" >&2; exit 1; }
mkdir -p -m 700 "$out/files" "$out/asset-review"

copied=0
assets=0
copy_file() {
  local rel="$1" destination="${2:-files}"
  local src="$HOME/$rel"
  [[ -f "$src" && ! -L "$src" ]] || return 0

  # Only regular individual files from the explicit allowlist below.
  mkdir -p "$out/$destination/$(dirname "$rel")"
  cp -p -- "$src" "$out/$destination/$rel"
  printf '%s\n' "$rel" >> "$out/${destination//\//-}-FILES.txt"
  if [[ "$destination" == "asset-review" ]]; then
    assets=$((assets+1))
  else
    copied=$((copied+1))
  fi
}

# Files confirmed in the owner's Nov 5, 2026 path inventory.
# Omit all historical backups, runtime cache, browser profiles and secrets.
while IFS= read -r rel; do
  [[ -z "$rel" || "$rel" = \#* ]] && continue
  copy_file "$rel"
done <<'CONFIG_FILES'
.config/hypr/hypridle.conf
.config/hypr/hyprland.lua
.config/hypr/hyprlock.conf
.config/hypr/reactor.lua
.config/wayle/config.toml
.config/wayle/runtime.toml
.config/wayle/styles/index.scss
.config/wayle/themes/arasaka-crimson.toml
.config/wayle/tombi.toml
.config/quickshell/arasaka-dock/shell.qml
.config/quickshell/arasaka-screenshot-menu/shell.qml
.config/quickshell/arasaka-splash/shell.qml
.config/quickshell/corposlave-reactor/cava.conf
.config/quickshell/corposlave-reactor/shell.qml
.config/quickshell/corposlave/cava.conf
.config/quickshell/corposlave/shell.qml
.config/quickshell/corposlave/status.sh
.config/kitty/kitty.conf
.config/kitty/arasaka-finish.conf
.config/kitty/arasaka-layout.conf
.config/kitty/arasaka-theme.conf
.config/spicetify/Themes/StarryNight-Arasaka/color.ini
.config/spicetify/Themes/StarryNight-Arasaka/theme.js
.config/spicetify/Themes/StarryNight-Arasaka/user.css
.local/bin/arasaka-awake
.local/bin/arasaka-can-lock
.local/bin/arasaka-keyfx
.local/bin/arasaka-keyfx-send
.local/bin/arasaka-lock
.local/bin/arasaka-screenshot
.local/bin/arasaka-welcome
.local/bin/corposlave-reactor-toggle
.config/systemd/user/arasaka-awake.service
.config/systemd/user/arasaka-keyfx.service
CONFIG_FILES

# Image assets are staged separately: visual review and redistribution-rights
# decision required before any are uploaded. They may contain brand IP.
while IFS= read -r rel; do
  [[ -z "$rel" || "$rel" = \#* ]] && continue
  copy_file "$rel" asset-review
done <<'ASSET_FILES'
.config/hypr/arasaka-lock-logo.png
.config/quickshell/arasaka-splash/arasaka-logo.png
.config/quickshell/corposlave/arasaka-logo.png
.config/quickshell/arasaka-dock/icons/apps.png
.config/quickshell/arasaka-dock/icons/apps.svg
.config/quickshell/arasaka-dock/icons/discord.png
.config/quickshell/arasaka-dock/icons/discord.svg
.config/quickshell/arasaka-dock/icons/notes.png
.config/quickshell/arasaka-dock/icons/notes.svg
.config/quickshell/arasaka-dock/icons/spotify.png
.config/quickshell/arasaka-dock/icons/spotify.svg
.config/quickshell/arasaka-dock/icons/zen.png
.config/quickshell/arasaka-dock/icons/zen.svg
ASSET_FILES

for frame in {00..11}; do
  copy_file ".config/quickshell/corposlave/glitch_frames/frame_$frame.png" asset-review
done

# Version manifest: executable locations and package versions; no env dump or
# entire shell command history, because those can contain credentials.
{
  echo "Capture date: $(date --iso-8601=seconds)"
  echo "Kernel: $(uname -r)"
  sed -n 's/^PRETTY_NAME=//p' /etc/os-release | tr -d '"'
  for app in hyprctl hyprlock qs cava wayle kitty git; do
    if command -v "$app" >/dev/null 2>&1; then
      printf '%s executable: %s\n' "$app" "$(command -v "$app")"
    fi
  done
  hyprctl version 2>/dev/null | head -12 || true
  hyprlock --version 2>/dev/null | head -4 || true
} > "$out/HOST_VERSION.txt"

cat > "$out/REVIEW_FIRST.txt" <<'NOTE'
NOTHING WAS UPLOADED. NO RUNNING CONFIGURATION WAS MODIFIED.

files/ contains code and text configurations from a strict allowlist.
asset-review/ contains local PNG/SVG files for a separate visual/licensing review.
Do not upload asset-review/ automatically. Original Cyberpunk audio is excluded.

Before sharing files or committing:
* Review text for secrets, access tokens, work/customer data, network URLs,
  hostnames, email addresses, home paths, and executable download commands.
* Check all code for access to keyboard events, logs, and devices.
* Confirm third-party themes, logos, icons and splash assets can be shared.
* Do not copy Chrome/Zen browser profiles, cookies, or the entire ~/.config tree.
* GitHub private repositories still store and share any files you upload.

Next: inspect the captured file listing, then review content locally.
NOTE

printf 'Copied %s configuration/script files and %s separate image assets.\n' "$copied" "$assets"
printf 'Local review directory: %s\n' "$out"
printf 'No files were uploaded, committed, or modified in the running desktop.\n'
