# Arasaka Keyboard FX v0.3 — recovered source

**Status:** The real receiver, the C sender source, and the existing toggle wrapper have been recovered from the owner's November 5, 2026 workstation. They are archived for documentation and reproduction, **not packaged for automatic deployment**. No proprietary sound recordings or precompiled sender binaries are included.

## What each file does

- `receiver.py` — Subscribes to the local Hyprland `socket2` event stream, accepts only `custom>>arasaka-keyfx,letter|enter|space|backspace`, reads an optional local Unix datagram socket for diagnostics, and mixes user-supplied PCM samples through `libpulse-simple.so.0` (PulseAudio/PipeWire-Pulse compatibility). No outbound network client or text keystroke logging was found in the recovered code.
- `sender.c` — Optional one-shot local Unix datagram sender for manual test categories. The installed Hyprland hook emits compositor events directly and **does not require launching the sender per keystroke**. The source replaces the previously undocumented compiled ELF.
- `toggle.sh` — The accepted user-local `arasaka-keyfx` wrapper, copied byte-for-byte from the workstation snapshot, controlling the user systemd service.
- `historical/` — Original v0.3 installation and migration scripts, preserved for audit. **Do not execute them from this folder:** the old installer expects a separate `keyfx/` bundle with resources not included in the recovered historical archive, and the current bar/hook are already integrated in the snapshot.

## Requirements

Tested only on the owner's Arch Linux + Hyprland **0.57.1 Lua configuration**, Python **3.14**, PipeWire-Pulse and `libpulse-simple.so.0`; local `cc` compiler for the optional sender. Files are tied to the `corposlave` user and absolute `/home/corposlave` service paths. Verify `hyprctl version`, `command -v python3`, and `ldconfig -p | grep libpulse-simple` on the target host before rebuilding. This repository does not install packages.

## Required user-provided audio format

The **actual final receiver source** expects these **WAV filenames**, not the original `.m4a` sample names:

```text
~/.local/share/arasaka-keyfx/sounds/
  letter_01.wav ... letter_19.wav   # exactly 19 alternatives; other matching letter_*.wav are also detected
  enter.wav
  space.wav
  backspace.wav
```

All files must be **48,000 Hz, mono, uncompressed PCM signed 16-bit**. To convert a file you have permission to use, an example with FFmpeg is:

```bash
ffmpeg -i YOUR_LICENSED_INPUT_AUDIO -ac 1 -ar 48000 -c:a pcm_s16le letter_01.wav
```

Repeat for the other clips. Replace the input filename with your own licensed audio; **do not commit extracted Cyberpunk 2077/Opera GX recordings**. Use your own compositions or audio for which you have the needed rights. No default samples are included.

## Reconstruct on the original user (manual, opt-in)

Read each command first. No installation command below is run automatically by GitHub or this archive. From the repository root:

```bash
# Confirm the original user/account and inspect existing files first:
id -un
ls -l ~/.local/share/arasaka-keyfx/ ~/.local/bin/arasaka-keyfx ~/.config/systemd/user/arasaka-keyfx.service 2>/dev/null

# On a NEW or separately backed-up installation only:
mkdir -p ~/.local/share/arasaka-keyfx/sounds ~/.local/bin ~/.config/systemd/user
install -m 644 components/keyboard-fx-v0.3/receiver.py ~/.local/share/arasaka-keyfx/receiver.py
cc -O2 -Wall -Wextra components/keyboard-fx-v0.3/sender.c -o ~/.local/bin/arasaka-keyfx-send
install -m 755 components/keyboard-fx-v0.3/toggle.sh ~/.local/bin/arasaka-keyfx
install -m 644 workstation/config/systemd/user/arasaka-keyfx.service ~/.config/systemd/user/arasaka-keyfx.service
systemctl --user daemon-reload
```

**Do not run these install commands over the owner's active working configuration without taking backups first.** The Hyprland `input.keyboard.key` callback is already in [`workstation/config/hypr/hyprland.lua`](../../workstation/config/hypr/hyprland.lua), and the top-bar toggle is already in [`workstation/config/quickshell/corposlave/shell.qml`](../../workstation/config/quickshell/corposlave/shell.qml). No patching of those files is needed after restoring the accepted snapshot. If using another Hyprland version or a normal `hyprland.conf`, the callback must be adapted and tested rather than copied blindly.

Once all **22 licensed WAV files** are present and verified:

```bash
~/.local/bin/arasaka-keyfx status
~/.local/bin/arasaka-keyfx on
~/.local/bin/arasaka-keyfx-send letter   # optional one-shot speaker test
~/.local/bin/arasaka-keyfx off          # return to OFF
```

Do **not** enable the service at startup unless you specifically want keyboard audio active every session. It is designed to be OFF until you toggle it through the bar.

## Keyboard-input threat model

The Lua callback processes raw key codes, classifies them, and emits *only four categories* as public compositor events. These events still expose typing **timing and categories**, even while the sound receiver is stopped. Other software with access to the compositor event stream may observe them. The receiver does not log typed characters or transmit them to the internet, based on the recovered source, but this is a targeted code review, **not a security guarantee**. Disable the source hook when working with credentials or other sensitive information if the event-emission risk is unacceptable. See [Keyboard Audio](../../docs/KEYBOARD_AUDIO.md) and [Security](../../docs/SECURITY.md).

## Verification performed on archive

- `python3 -m py_compile` for the recovered receiver/migration scripts.
- `cc -fsyntax-only -Wall -Wextra` for recovered `sender.c`.
- Category parser tests for four accepted types and malformed/unknown events.
- Static inspection for outbound network code, credential logging and keycode-to-character transmission.

These checks did **not** test sound playback or Hyprland behavior on a fresh machine. Upstream versions and sound licensing remain external dependencies.
