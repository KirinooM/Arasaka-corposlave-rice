# Deployment path mapping

The code snapshot is deliberately organized as `workstation/config/` and `workstation/bin/` so GitHub stays understandable. These are the **exact on-device destinations**:

| Repository source | Deployment destination |
| --- | --- |
| `workstation/config/hypr/**` | `~/.config/hypr/**` |
| `workstation/config/quickshell/**` | `~/.config/quickshell/**` |
| `workstation/config/wayle/**` | `~/.config/wayle/**` |
| `workstation/config/kitty/**` | `~/.config/kitty/**` |
| `workstation/config/spicetify/**` | `~/.config/spicetify/**` |
| `workstation/config/systemd/user/**` | `~/.config/systemd/user/**` |
| `workstation/bin/**` | `~/.local/bin/**` |

For **review only**, these commands show what would be copied, without changing the system:

```bash
cd ~/Downloads/Arasaka-corposlave-rice
rsync -ani workstation/config/ "$HOME/.config/"
rsync -ani workstation/bin/ "$HOME/.local/bin/"
```

`rsync` is not a mandatory dependency of the workstation; these commands only illustrate the mapping. The repository contains exact host-specific paths in some QML, Lua, TOML and systemd files; changing username, installation layout or monitor names requires editing and retesting the configuration.

Do **not** treat a Git checkout as the entire workstation: the user-built Hyprlock binary, shell startup hook, dashboard audio effect, external wallpaper files, original keyboard audio and system login manager configuration still require separate recovery. The keyboard receiver/source and custom visual assets **have** now been added.


### Recovered code and visuals (2026-11-05)

- `components/keyboard-fx-v0.3/receiver.py` → `~/.local/share/arasaka-keyfx/receiver.py` (manual install, backed-up machine only).
- `components/keyboard-fx-v0.3/sender.c` → compile to `~/.local/bin/arasaka-keyfx-send`; no prebuilt ELF shipped.
- `components/keyboard-fx-v0.3/toggle.sh` → `~/.local/bin/arasaka-keyfx` (already present in the source snapshot).
- `workstation/config/quickshell/corposlave/glitch_frames/frame_00.png`–`frame_11.png` → matching `~/.config/quickshell/corposlave/glitch_frames/`.
- `workstation/config/quickshell/arasaka-dock/icons/{apps,discord,notes,spotify,zen}.{png,svg}` → matching `~/.config/quickshell/arasaka-dock/icons/`.
- `workstation/config/hypr/arasaka-lock-logo.png`, `workstation/config/quickshell/{arasaka-splash,corposlave}/arasaka-logo.png` → original work-account QML/Hyprlock resource paths.

Visual assets are unofficial fan work and require rights review prior to public redistribution. Refer to [Asset Manifest](../assets/ASSET_MANIFEST.md).
