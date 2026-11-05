# Installation, testing, and recovery

This documents **how to reconstruct the owner's November 2026 Arch Linux workstation**, not a generally supported installation procedure. A clean rebuild is **not yet complete** because some assets/binaries are missing. Follow the status page before attempting deployment.

## 0. Target host and minimum prerequisites

- Arch Linux, session account `corposlave` (local home `/home/corposlave`).
- Hyprland 0.57.1 **with Lua configuration**; conventional `hyprland.conf` recipes are not substitutes.
- Quickshell (`qs`), Wayle, Kitty, CAVA and Hypridle.
- PipeWire/`wpctl`, `playerctl`, `powerprofilesctl`, NetworkManager, Qt/Quickshell Wi-Fi and Bluetooth support where those widgets are used.
- Screenshot features: `grim`, `slurp`, `wl-clipboard` (`wl-copy`), `fuzzel`, `notify-send`.
- Python 3 for Kitty greeting and keyboard FX receiver (receiver source is not yet included).
- `rsync` for the optional, guarded local-copy procedure below. This repository **does not install Arch packages**.

Inspect the actual host versions at [HOST.md](HOST.md) and the file mapping at [FILE_MAP.md](FILE_MAP.md).

```bash
cat /etc/os-release
hyprctl version
hyprlock --version
for tool in qs wayle kitty cava hypridle wpctl grim slurp wl-copy fuzzel playerctl python3 rsync; do
  command -v "$tool" || echo "MISSING: $tool"
done
```

## 1. Clone and review the snapshot

The repository is private. Authenticate GitHub through your own SSH key or approved credential manager; do not paste account passwords/tokens into a shell history.

```bash
cd ~/Downloads
git clone git@github-corposlave:KirinooM/Arasaka-corposlave-rice.git
cd Arasaka-corposlave-rice
```

The `github-corposlave` SSH host alias is specific to the owner's laptop. Use the ordinary `git@github.com:` URL on machines without that SSH alias.

**Before copying, examine** `workstation/config/hypr/hyprland.lua`, `workstation/config/hypr/hypridle.conf`, systemd user units and the binary paths they reference. In particular, the custom Hyprlock executable and keyFX receiver are not included.

## 2. Dry-run (no changes)

**The recommended first step.** This shows candidate files and potential changes without touching the desktop:

```bash
bash scripts/restore-snapshot.sh
```

Equivalent direct `rsync` previews:

```bash
rsync -ani workstation/config/ "$HOME/.config/"
rsync -ani workstation/bin/ "$HOME/.local/bin/"
```

`workstation/config/` maps to `~/.config/`, and `workstation/bin/` maps to `~/.local/bin/`. There is intentionally **no `--delete` option**.

## 3. Optional explicit restore on the original user

Do this only after taking a system snapshot and confirming that a TTY login/recovery path works. The project owner should run it only on the intended work account, never their personal account.

```bash
# Review scripts/restore-snapshot.sh first.
bash scripts/restore-snapshot.sh --apply
```

The script creates a new timestamped backup directory for overwritten files under `~/Downloads`, copies only the tracked text configurations/scripts, and does **not** start services, restart Hyprland, alter PAM, or install packages. It rejects root and accounts other than `corposlave`.

**Do not run** this on a new host without adapting absolute `/home/corposlave` paths, existing monitor names and missing asset references.

## 4. Hyprland + bar + dashboard + dock + splash

The confirmed login callback in `hyprland.lua` starts:

```lua
hl.exec_cmd("qs -c corposlave")
hl.exec_cmd("systemctl --user stop arasaka-awake.service")
hl.exec_cmd("hypridle")
hl.exec_cmd("wayle panel start")
hl.exec_cmd("qs -c arasaka-dock")
hl.exec_cmd("sh -c 'sleep 1; exec qs -c arasaka-splash'")
```

The top bar is **Quickshell**, not Wayle. `wayle/config.toml` intentionally hides Wayle's own bar. The Quickshell QML uses local images/sound not included here, so backgrounds/logos may be absent until the owner provides appropriately licensed media.

To inspect without making startup changes:

```bash
rg -n 'hl.on\("hyprland.start"|qs -c|wayle panel|hypridle' workstation/config/hypr/hyprland.lua
```

The dashboard toggle is **Super+Space** and uses Quickshell IPC `arasaka toggle`.

## 5. Reactor Core v1.3

The accepted Reactor is **on demand**, started by **Super+Alt+V**. The toggle script launches the separate Quickshell profile and toggles Hyprland's named special workspace through the Lua dispatcher. It is not meant to run all the time.

```bash
~/.local/bin/corposlave-reactor-toggle
# Log from a local test, if needed:
tail -n 60 "${XDG_RUNTIME_DIR:-/tmp}/corposlave-reactor.log"
```

The accepted v1.3 QML/CAVA configuration and window rule are in the snapshot; earlier v1.2 implementations had lag/size issues and must not be restored over this one.

## 6. Kitty theme and welcome animation

The root Kitty file includes three local configuration fragments:

```conf
include arasaka-theme.conf
include arasaka-layout.conf
include arasaka-finish.conf
enable_audio_bell no
```

The terminal greeting is the Python script `~/.local/bin/arasaka-welcome`. It animates characters for **0.7 seconds** each as they resolve. It does not read typed characters. It is safe to test in a terminal:

```bash
~/.local/bin/arasaka-welcome
ARASAKA_NO_ANIM=1 ~/.local/bin/arasaka-welcome
```

**Automatic Kitty/shell invocation not captured.** Check the running user's interactive shell configuration (`.zshrc`, `.bashrc`, or shell profile) for its startup hook; do not automatically append hooks without inspecting current shell state. For example, *if* using Zsh and intending to show the greeting on interactive sessions only, a deliberate hook can call `~/.local/bin/arasaka-welcome`, but should be tested for duplicate execution in subshells.

## 7. Lockscreen and Awake mode

The original work-user lock command is:

```bash
~/.local/bin/arasaka-lock
```

This wrapper invokes **a user-built Hyprlock v0.9.7 binary** at `~/.local/opt/corposlave-hyprlock/hyprlock`. The original source patch and version-pinned build script are now archived under [`components/hyprlock-scramble-v0.3/`](../components/hyprlock-scramble-v0.3/), while the binary is deliberately not distributed. Build only against matching Hyprlock **v0.9.7**, with the recovery checks described there. The system executable `/usr/bin/hyprlock` was preserved as fallback. **Do not ship an unaudited replacement lock application.**

`hypridle` is configured for a 300-second lock delay and calls the same launcher. The Awake service uses `systemd-inhibit` so automatic idle can be deferred, without affecting manual lock commands.

After restoring user units:

```bash
systemctl --user daemon-reload
systemctl --user status arasaka-awake.service
```

Do not enable any additional startup unit until its dependencies have been reviewed.

## 8. Keyboard sound FX — source incomplete

The top-bar button calls:

```bash
~/.local/bin/arasaka-keyfx toggle
~/.local/bin/arasaka-keyfx status
~/.local/bin/arasaka-keyfx off
```

This starts/stops `arasaka-keyfx.service` which invokes a missing receiver at `~/.local/share/arasaka-keyfx/receiver.py`. The Hyprland event hook is in the Lua config. No original game recordings or compiled event sender are included. **Do not enable** until the receiver has been imported, audited and supplied with licensed sounds. See [KEYBOARD_AUDIO.md](KEYBOARD_AUDIO.md) for privacy implications.

## 9. Screenshot workflow

Press `Print` or `F12` (or call `~/.local/bin/arasaka-screenshot`) to select a region using Slurp/Grim. The script copies the capture to the clipboard and presents a Quickshell Save/Discard menu, with Fuzzel fallback. Saved files go to `~/Pictures/Screenshots/`.

## 10. Wayle palette, wallpaper, and OSD

Wayle's runtime config selects a crimson palette and the OSD position. Its wallpaper paths point to **specific files in the owner's Downloads folder that were not archived**. On another host, change the paths to suitable local media. Avoid copying private or unlicensed artwork into Git.

## 11. Spicetify theme

StarryNight-Arasaka preserves the upstream theme files and Arasaka palette. Its source is MIT licensed with attribution; the upstream authors retain copyright. After inspecting the installed Spicetify version and confirming the target theme folder, the owner's theme can be selected with:

```bash
spicetify config current_theme StarryNight-Arasaka color_scheme Arasaka
spicetify apply
```

The original theme uses a `theme.js` and may require enabling JS injection in local Spicetify settings. Read the current [Spicetify theme documentation](https://spicetify.app/docs/development/themes/) before applying to a different Spotify build.

## 12. Rollback / recovery

- The guarded copy command writes timestamped overwritten-file backups to `~/Downloads/corposlave-restore-backup-*`.
- For on-device changes to the lockscreen, a tested TTY fallback and `/usr/bin/hyprlock` remain essential.
- Revert a Git change by restoring the backed-up files; do not use `rm -rf ~/.config` or sync with `--delete`.
- No script in this repository modifies boot order, partition tables, or other users' home directories.

**Maintenance:** documentation only, updates when necessary; no implied support or clean-install certification.

## 13. Recovered original component installers

The archived final packages live in `components/reactor-v1.3/` (includes upgrade installer, rollback, matched QML/CAVA) and `components/hyprlock-scramble-v0.3/` (pinned source patch and user-local build script). Both packages have historical pre-test documentation; their new archive notes clarify subsequent owner acceptance and provenance. Running their scripts is **not required** merely to back up the repository.

## 13. Keyboard FX v0.3 source recovered — rebuild notes

The full, actually deployed `receiver.py` and original `sender.c` source are now archived under [`components/keyboard-fx-v0.3/`](../components/keyboard-fx-v0.3/). The event hook and bar toggle already exist in the accepted `workstation/` snapshot. Refer to that component's README for the exact compile/copy commands, safety checks, and **48 kHz mono 16-bit WAV** requirements; older `.m4a` names were conversion **inputs**, not the actual runtime file names.

Do **not** execute the preserved historical v0.3 installer without reviewing it: its original `keyfx/` staging directory was not part of the recovery archive. The new manual restore steps are documented and do not auto-enable playback. No copyrighted Cyberpunk sounds are included.

## 14. Visual assets and licensing

The source tree now includes the actual 12 dashboard glitch frames, five custom dock icons (PNG and SVG), and the fan-rendered logo at its three expected paths under `workstation/config/`. The original filenames and paths are preserved for compatibility. See [asset manifest](../assets/ASSET_MANIFEST.md).

These are **personal, unofficial fan-work visuals** in a private repository. Their presence does **not** grant permission for public or commercial redistribution of third-party brands or game imagery. Original game audio remains excluded, and the dashboard `glitch.wav` plus wallpaper media are still absent.
