# Arasaka Keyboard FX v0.3 — behavior, paths, and privacy

## Owner-accepted experience

A right-island button in the Quickshell top bar toggles locally played mechanical keyboard effects, with OSD state feedback. It was intended to **start with playback OFF**; activating it starts a user-level systemd service.

The owner used **22 original Cyberpunk 2077 audio clips locally**: **19** randomly selected letter sounds and separate **Enter**, **Space**, and **Backspace** sounds. No such recordings are included in this repository. See [rights and asset policy](IP_AND_ASSETS.md).

## What the uploaded source actually proves

1. **Hyprland callback** — `workstation/config/hypr/hyprland.lua` subscribes to `input.keyboard.key` for pressed keys, maps accepted codes into four strings (`letter`, `space`, `enter`, `backspace`), then emits `arasaka-keyfx,<category>` as a custom compositor event.
2. **Quickshell interface** — `workstation/config/quickshell/corposlave/shell.qml` polls `systemctl --user is-active arasaka-keyfx.service`, displays the right-bar toggle state, and calls `~/.local/bin/arasaka-keyfx toggle` on click.
3. **Toggle wrapper** — `workstation/bin/arasaka-keyfx` starts and stops the systemd user service and reports its state.
4. **Receiver service** — `workstation/config/systemd/user/arasaka-keyfx.service` invokes `/usr/bin/python3 /home/corposlave/.local/share/arasaka-keyfx/receiver.py`.
5. **Missing dependencies** — `receiver.py` was **not included** in the uploaded capture; `arasaka-keyfx-send` was included only as a compiled ELF binary with **no recoverable source in this snapshot**. The ELF is excluded from Git as a binary without verified source/rebuild steps.

The UI and event-generation code are present, but a fresh installation **cannot reproduce audio playback** until the missing receiver and lawful local audio are supplied.

## Important privacy distinction

**OFF does not mean the compositor's event callback is disabled.** The callback in the captured Hyprland Lua config is registered whenever Hyprland starts. It can see hardware key events and emits *categories* for qualifying key presses independently of whether the sound receiver is running. Stopping `arasaka-keyfx.service` stops sound processing; it **does not unhook** the compositor callback or necessarily suppress category events on the local socket.

The captured callback does **not** intentionally publish the literal typed letters or passwords; it reduces selected keys to `letter`/`space`/`enter`/`backspace`. That does **not** make it private or secure: the sequence, timing, and special-key categories could leak information to other processes able to read compositor events, and the missing receiver has not been audited. The hook also receives raw keycode values locally before classification. No network exfiltration code was found in the captured hook and button scripts, but a complete end-to-end audit is not possible until the receiver and sender source are recovered.

**Until fully reviewed, don't use/enable this feature when entering passwords, employee credentials, customer data, or other sensitive input.** A future revision could optionally gate event emission behind an opt-in flag and exclude secure input contexts, but any such change must be designed and tested on the target Hyprland version; the archival snapshot deliberately preserves the final observed behavior rather than silently rewriting it.

## Historical shell commands

```bash
# Show state without enabling sound
~/.local/bin/arasaka-keyfx status

# Toggle from terminal (only after receiver and local audio are present)
~/.local/bin/arasaka-keyfx toggle

# Disable the sound receiver
~/.local/bin/arasaka-keyfx off

# Check the user unit
systemctl --user status arasaka-keyfx.service
```

On the owner's old installation a patch archive named `arasaka_keyfx_v03.zip` was used, but its exact source is not part of the current capture. Do not rely on unverified historical installation scripts.

## Sound files and paths

The earlier configuration described 19 letter samples plus Enter/Space/Backspace, with identifiers like `TYPING_LETTER_001.m4a` through `TYPING_LETTER_019.m4a`, `TYPING_ENTER_02.m4a`, `TYPING_SPACE_01.m4a`, and `TYPING_BACKSPACE_01.m4a`.

**These filenames are historical, not verified against the missing final receiver.** Once `receiver.py` is available, it will be possible to document the exact folder and names. To use *appropriately licensed* audio, either rename/place local clips into the receiver's expected directory or edit the receiver's path mapping to reference the actual local files. Never commit extracted proprietary game audio or publish instructions for bypassing the game's protections.

## Explicit limitations

- Keyboard sound service source is **incomplete**.
- Sound recordings are **not redistributable as part of this repository without appropriate permission**.
- This feature should never be described as non-keylogging, privacy-preserving, or disabled at the compositor level merely because the bar toggle reads OFF.
- Source review is still required for the event sender and receiver before providing a portable installer.
