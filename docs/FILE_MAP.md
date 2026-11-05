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

Do **not** treat a Git checkout as the entire workstation: binaries, the `receiver.py` component, visual assets, shell startup hook, original keyboard audio and login manager configuration still require separate recovery.
