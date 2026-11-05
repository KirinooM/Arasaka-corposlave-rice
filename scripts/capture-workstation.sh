#!/usr/bin/env bash
# Conservative, local-only inventory/capture. Does not upload or commit.
set -euo pipefail
if [[ "${EUID}" -eq 0 ]]; then
  echo "Run as your normal work user, not root." >&2
  exit 1
fi
umask 077
stamp="$(date +%Y%m%d-%H%M%S)"
out="$HOME/Downloads/corposlave-config-review-$stamp"
if [[ -e "$out" ]]; then
  echo "Destination already exists, aborting: $out" >&2
  exit 1
fi
mkdir -p "$out/files"
copied=0
copy_known() {
  local relative="$1"
  local src="$HOME/$relative"
  if [[ -f "$src" && ! -L "$src" ]]; then
    mkdir -p "$out/files/$(dirname "$relative")"
    cp -p -- "$src" "$out/files/$relative"
    printf '%s\n' "$relative" >> "$out/COPIED_FILES.txt"
    copied=$((copied+1))
  fi
}
# Explicit allowlist only: never copy browser profiles, storage, or keyrings.
for relative in \
  .config/hypr/hyprland.lua \
  .config/hypr/reactor.lua \
  .config/hypr/hyprlock.conf \
  .config/hypr/hypridle.conf \
  .config/hypr/hyprpaper.conf \
  .config/hypr/hyprsunset.conf \
  .config/quickshell/shell.qml \
  .config/quickshell/corposlave-reactor/shell.qml \
  .config/quickshell/corposlave-reactor/cava.conf \
  .local/bin/arasaka-lock \
  .local/bin/corposlave-reactor-toggle \
  .config/kitty/kitty.conf \
  .config/swayosd/config.toml \
  .config/rofi/config.rasi \
  .config/wayle/config.json
do
  copy_known "$relative"
done
{
  echo "Capture date: $(date --iso-8601=seconds)"
  echo "OS: $(cat /etc/os-release | sed -n 's/^PRETTY_NAME=//p' | tr -d '"')"
  echo "Kernel: $(uname -r)"
  for app in hyprctl hyprlock qs cava; do
    if command -v "$app" >/dev/null 2>&1; then
      printf '%s executable: %s\n' "$app" "$(command -v "$app")"
    fi
  done
  hyprctl version 2>/dev/null | head -12 || true
  hyprlock --version 2>/dev/null | head -4 || true
} > "$out/HOST_VERSION.txt"
cat > "$out/REVIEW_FIRST.txt" <<'EOF'
DO NOT UPLOAD THIS FOLDER WITHOUT REVIEW.
Search all copied files for passwords, tokens, private paths, work identifiers,
private artwork, unlicensed assets, and links to restricted infrastructure.
A private repo is still accessible to invited collaborators.
Do not upload browser profiles, Wi-Fi secrets, VPN configs or keyrings.
EOF
printf 'Staged %s files locally at: %s\n' "$copied" "$out"
printf 'Nothing has been uploaded, committed, or changed in the live configuration.\n'
