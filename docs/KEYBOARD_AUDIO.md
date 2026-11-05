# Arasaka Keyboard FX v0.3 — actual source and privacy

## Verified architecture

The original running implementation has now been recovered and reviewed:

1. `workstation/config/hypr/hyprland.lua` registers `hl.on("input.keyboard.key", ...)` and classifies recognized key *codes* into only `letter`, `enter`, `space` and `backspace`. The compositor emits `custom>>arasaka-keyfx,<category>` through its standard local event stream.
2. `components/keyboard-fx-v0.3/receiver.py` subscribes to the **local Hyprland socket2 Unix socket**, filters only those four event categories, and plays samples using the local `libpulse-simple` output library. It also accepts the same categories over a per-user Unix datagram socket for testing.
3. `components/keyboard-fx-v0.3/sender.c` is an optional, one-shot category sender for the diagnostic socket. The live Hyprland callback emits events **directly** and does not spawn this binary per keystroke.
4. `workstation/bin/arasaka-keyfx` controls `arasaka-keyfx.service` using systemd; the top-right Quickshell button toggles the service and polls its state. The intended default is **OFF at login**.
5. `workstation/config/systemd/user/arasaka-keyfx.service` invokes the receiver from `/home/corposlave/.local/share/arasaka-keyfx/receiver.py`, as on the owner's machine.

The original source was tested for Python syntax, C syntax and accepted/rejected event category parsing. A static review found **no code that logs literal typed characters or transmits them over the internet** in the recovered receiver/sender. This is not a security certification; actual behavior and external dependencies have not been formally audited.

## Critical privacy limitation

**OFF means the sound receiver is stopped, not that the keyboard event callback is removed.** The compositor callback continues handling eligible keypress events and publishing **categories and timing** on its event socket. Even category sequences and typing rhythm can be sensitive. Any other program able to read local Hyprland events might observe those categories.

The callback locally receives a keycode before categorizing it; it intentionally does not publish that code. While the receiver ignores other events, the compositor and other privileged applications may observe more input information. Do not use this subsystem for confidential typing unless the event-hook risk is acceptable. For strong privacy, **remove/disable the source hook**, not merely the sound-player service, then reload Hyprland through your normal protected configuration workflow.

## What sound files the FINAL code expects

The previous documentation described the owner's source **`.m4a` game/Opera GX Cyberpunk 2077 clips**. Those were the inputs used during local creation, **not the runtime file format**. The recovered receiver source actually requires 22 **WAV** clips at:

```text
~/.local/share/arasaka-keyfx/sounds/letter_01.wav ... letter_19.wav
~/.local/share/arasaka-keyfx/sounds/enter.wav
~/.local/share/arasaka-keyfx/sounds/space.wav
~/.local/share/arasaka-keyfx/sounds/backspace.wav
```

`letter_*.wav` is a glob; it must resolve to exactly **19** letter clips. All files must be **48,000 Hz, 1-channel, signed 16-bit PCM**. The receiver loads the four categories at process start, rather than invoking a separate sound player for every keystroke.

No sounds are shipped. Use original or appropriately licensed samples and either match those names/directory or adapt `SAMPLES` and the filename glob in `receiver.py`; resample to the specified format. See the complete [KeyFX rebuild guide](../components/keyboard-fx-v0.3/README.md).

## Historical installer caution

Recovered `historical/install.sh`, `enable-hook.py` and `patch-bar.py` were the files used during v0.3 development, but the historical installer expects a separate `keyfx/` directory which **was not fully captured**. They are preserved for documentation and **are not a verified, ready-to-run installer**. The current workstation snapshot already includes the final Lua hook and bar toggle; rebuilding should use the manual commands in the component README rather than running those migration scripts.

## Copyright disclosure

This feature was originally configured with local **Cyberpunk 2077 / Opera GX** audio samples. Any associated recordings, artwork and trademarks belong to their owners. CD PROJEKT RED's [Fan Content Guidelines](https://www.cdprojektred.com/en/fan-content) allow certain unofficial, noncommercial creations but are not a blanket license to redistribute extracted sound effects. The [User Agreement](https://regulations.cdprojektred.com/en/user_agreement) protects game audio. This repository contains **only code and documentation**, not game sounds. Users must provide sounds whose use and distribution are lawful.

The project is an **unofficial fan work and is not approved or endorsed by CD PROJEKT RED**.
