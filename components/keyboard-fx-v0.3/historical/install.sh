#!/usr/bin/env bash
set -euo pipefail
if [[ "$(id -un)" != "corposlave" ]]; then
  echo 'Run as corposlave (no sudo)' >&2; exit 1
fi
src=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
command -v cc >/dev/null || { echo 'C compiler not installed (cc)' >&2; exit 1; }
python3 - <<'PYTEST'
import ctypes
ctypes.CDLL('libpulse-simple.so.0')
print('Audio library detected')
PYTEST
stamp=$(date +%Y%m%d-%H%M%S)
svc=arasaka-keyfx.service
was_active=no
if systemctl --user --quiet is-active "$svc"; then
  was_active=yes
  systemctl --user stop "$svc"
fi
folder="$HOME/.local/share/arasaka-keyfx"
mkdir -p "$HOME/.local/share" "$HOME/.local/bin" "$HOME/.config/systemd/user"
if [[ -d "$folder" ]]; then
    mv "$folder" "$folder.backup-$stamp"
fi
cp -a "$src/keyfx" "$folder"
cc -O2 -Wall -Wextra "$folder/sender.c" -o "$HOME/.local/bin/arasaka-keyfx-send"
install -m755 "$folder/toggle.sh" "$HOME/.local/bin/arasaka-keyfx"
unit="$HOME/.config/systemd/user/$svc"
if [[ -e "$unit" ]]; then cp -a "$unit" "$unit.backup-$stamp"; fi
cat > "$unit" <<UNIT
[Unit]
Description=Arasaka Keyboard FX - original user-provided sounds, category-only events
After=pipewire-pulse.service

[Service]
Type=simple
ExecStart=/usr/bin/python3 $folder/receiver.py
Restart=on-failure
RestartSec=2
NoNewPrivileges=yes

[Install]
WantedBy=default.target
UNIT
systemctl --user daemon-reload
if [[ "$was_active" == yes ]]; then systemctl --user start "$svc"; fi
printf 'Keyboard FX v0.3 installed. Previous files backed up (suffix %s).\n' "$stamp"
echo 'Service was:' "$was_active" '(not auto-enabled by installer)'
echo 'Next: python3 ~/Downloads/arasaka_keyfx_v03/enable-hook.py'
