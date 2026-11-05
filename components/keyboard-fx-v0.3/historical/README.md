# Arasaka Keyboard FX v0.3 (official user-provided Opera GX audio, unofficial Hyprland integration)

This version replaces the per-key spawned helper of v0.2 with a low-overhead `hl.dsp.event(...)` category event and a persistent socket2 listener. Only `letter`, `space`, `enter`, or `backspace` are sent. No passwords or characters are sent to or recorded by the audio service; still exposes typing timing and sound categories to apps able to read local Hyprland events. **Mute while entering passwords or sensitive data.**

## Upgrade (after saving work)

```bash
bsdtar -xf ~/Downloads/arasaka_keyfx_v03.zip -C ~/Downloads
bash ~/Downloads/arasaka_keyfx_v03/install.sh
python3 ~/Downloads/arasaka_keyfx_v03/enable-hook.py
hyprctl reload
hyprctl configerrors
```

Test samples without typing: 

```bash
~/.local/bin/arasaka-keyfx on
~/.local/bin/arasaka-keyfx-send letter
~/.local/bin/arasaka-keyfx-send enter
```

Then type in a non-sensitive text field and confirm audio follows the keystrokes. Toggle service off: `~/.local/bin/arasaka-keyfx off`.

## Right-island button

If already installed by v0.2, no additional patch needed. Otherwise:

```bash
python3 ~/Downloads/arasaka_keyfx_v03/patch-bar.py
qs -c corposlave kill
qs -c corposlave
```

This patch is guarded: if layout doesn't match, it leaves the file unchanged. Preserve any existing running-shell setup.

## Startup / persistence

By default this **does not automatically turn on audio at login** (the bar and button will still show). Opt-in to auto-enable using:

```bash
systemctl --user enable --now arasaka-keyfx.service
```

Disable auto-enable and stop immediately:

```bash
systemctl --user disable --now arasaka-keyfx.service
```

## Rollback

Stop listener: `~/.local/bin/arasaka-keyfx off`.
Remove only the block between `-- ARASAKA KEYFX V0.3 BEGIN` and `-- ARASAKA KEYFX V0.3 END` from `~/.config/hypr/hyprland.lua`, reload. Older v0.2 copies are in `~/.local/share/arasaka-keyfx.backup-*`, and `hyprland.lua.before-keyfx-v03-*` is backed up. You can also just leave the hook present and disable the service.
