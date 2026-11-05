#!/usr/bin/env bash
# Local-only discovery: list candidate file paths, do not copy their contents.
set -euo pipefail
[[ "${EUID}" -ne 0 ]] || { echo "Run as your normal work user." >&2; exit 1; }
umask 077
stamp="$(date +%Y%m%d-%H%M%S)"
out="$HOME/Downloads/corposlave-inventory-$stamp.txt"
mkdir -p "$HOME/Downloads"
{
  echo "# Corposlave on-device configuration candidates"
  echo "# Generated: $(date --iso-8601=seconds)"
  echo "# Paths only; no file content copied or uploaded"
  for dir in \
    "$HOME/.config/hypr" \
    "$HOME/.config/wayle" \
    "$HOME/.config/quickshell" \
    "$HOME/.config/kitty" \
    "$HOME/.config/rofi" \
    "$HOME/.config/swayosd" \
    "$HOME/.config/spicetify/Themes" \
    "$HOME/.config/vesktop/themes" \
    "$HOME/.local/bin"; do
    [[ -d "$dir" ]] || continue
    echo ""
    echo "## $dir"
    find "$dir" -maxdepth 4 -type f \
      ! -name '*.bak' ! -name '*.backup' ! -name '*.log' \
      ! -name '*.sqlite*' ! -name '*.db' ! -name '*.m4a' \
      ! -name '*.mp3' ! -name '*.wav' ! -name '*.mp4' \
      ! -path '*/.git/*' ! -path '*/cache/*' \
      -print | LC_ALL=C sort
  done
  echo ""
  echo "# Also review user-local systemd units (names only)"
  if [[ -d "$HOME/.config/systemd/user" ]]; then
    find "$HOME/.config/systemd/user" -maxdepth 2 -type f -print | LC_ALL=C sort
  fi
} > "$out"
echo "Local inventory written: $out"
echo "Nothing was changed in the desktop or uploaded."
