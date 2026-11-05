# Installation, operation, and recovery

**Scope:** Arch Linux, Hyprland with Lua-based configuration, user account `corposlave`. These commands document **the particular setup used**, not a generic Arch bootstrap. Execute as a normal user unless stated otherwise.

## Requirements and version checks

```bash
cat /etc/os-release
hyprctl version
hyprlock --version
command -v qs
command -v cava
command -v jq
command -v python3
```

Quickshell (`qs`), CAVA, Hyprland and Python were already available on the target system. No sudo access was required for user-local reactor customization. Do not assume your system has the same tools or Hyprland dispatcher syntax.

## Reactor Core v1.3 (final accepted)

The v1.3 package is an **upgrade installer**: it expects the reactor v1 files to already exist at `~/.config/quickshell/corposlave-reactor/` and a reactor window rule at `~/.config/hypr/reactor.lua`. It is **not** a clean-install bootstrap.

From the extracted final source package:

```bash
cd ~/Downloads
unzip -o corposlave-reactor-v1.3.zip
bash ./corposlave-reactor-v1.3/install.sh
```

This backs up the reactor files, replaces `shell.qml` and `cava.conf`, removes the former fixed `1450 x 840` window rule if present, and reloads Hyprland. It is intentionally isolated from the Wayle dashboard.

```bash
# Toggle the on-demand overlay:
~/.local/bin/corposlave-reactor-toggle

# The registered shortcut does the same:
# Super+Alt+V

# Inspect launch errors:
tail -50 "${XDG_RUNTIME_DIR}/corposlave-reactor.log"
```

**Important:** this setup uses a **Lua dispatcher** for the named special workspace; legacy `hyprctl dispatch togglespecialworkspace reactor` is not valid on this host. The known working form was:

```bash
hyprctl dispatch 'hl.dsp.workspace.toggle_special("reactor")'
```

The reactor is **launched on demand**, not a permanently running startup service. The shortcut persists after login because its Hyprland configuration loads on session initialization.

CAVA is configured for 60 audio updates per second; that is **not** a measured rendering frame rate.

### Reactor rollback

The v1.3 installer writes a timestamped backup directory and prints an exact rollback command. Use the included `rollback.sh` with that directory; do not restore from an arbitrary previous version.

## Hyprlock Scramble v0.3 (final accepted)

The source package contains `build.sh`, `apply_scramble.py`, and testing instructions. It targets **Hyprlock v0.9.7**; check `hyprlock --version` and build dependencies before proceeding.

```bash
cd ~/Downloads
unzip -o corposlave-lock-scramble-v0.3.zip
cd corposlave-lock-scramble-v0.3
bash ./build.sh
```

The build uses the official upstream source and installs the custom user-local binary at:

```
~/.local/opt/corposlave-hyprlock/hyprlock
```

**Do not remove `/usr/bin/hyprlock`.** First confirm that a separate TTY login and return to the graphical session are possible. Test the standalone binary from an active local session:

```bash
~/.local/opt/corposlave-hyprlock/hyprlock --grace 0
```

The owner confirmed that the real 700 ms scramble effect worked.

### Make it the usual lockscreen

On the target host, `Super+L` executes `/home/corposlave/.local/bin/arasaka-lock`. The hypridle configuration has:

```ini
lock_cmd = pidof hyprlock || /home/corposlave/.local/bin/arasaka-lock
```

The accepted final launcher is:

```bash
#!/usr/bin/env bash
# Manual locking must work even in Awake mode.
if pidof hyprlock >/dev/null; then exit 0; fi
exec /home/corposlave/.local/opt/corposlave-hyprlock/hyprlock -c /home/corposlave/.config/hypr/hyprlock.conf
```

To make only that change to an already-working `arasaka-lock` script:

```bash
cp -p ~/.local/bin/arasaka-lock ~/.local/bin/arasaka-lock.backup
sed -i 's#/usr/bin/hyprlock -c#/home/corposlave/.local/opt/corposlave-hyprlock/hyprlock -c#' ~/.local/bin/arasaka-lock
```

Then test `Super+L`. Automatic locking calls the same launcher. **Do not replace lock/PAM infrastructure with a visual-only imitation.**

### Lock rollback

Restore the original launcher:

```bash
cp -p ~/.local/bin/arasaka-lock.backup ~/.local/bin/arasaka-lock
```

The system binary remains available at `/usr/bin/hyprlock`. A failed Wayland session locker should not be force-killed as an unlock workaround; use a verified recovery path.

## Workstation-wide restore

This repository is **not** yet a complete workstation restore image. Before any full restore, capture and review final Hyprland, Wayle, dock, Kitty, wallpaper and login configuration files. See [capture](CAPTURE.md).
