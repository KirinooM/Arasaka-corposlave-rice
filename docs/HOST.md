# Host and version baseline

**Collected from the user's actual `corposlave` session on 2026-11-05 at 03:38:16 (America/New_York).**

| Detail | Observed value |
| --- | --- |
| OS | Arch Linux, rolling release |
| Kernel | `7.2.11-arch1-1` |
| Hyprland | `0.57.1` (commit `acc1aa0bfd4bd575dcb0f76c35ccf12b660a1ab9`) |
| Hyprlock | `0.9.7` system executable `/usr/bin/hyprlock` |
| User account | `corposlave` |
| Home path | `/home/corposlave` |
| Configuration format | Hyprland **Lua** (`hyprland.lua`), not the usual INI-only recipes |
| Installed binaries confirmed | `/usr/bin/hyprctl`, `/usr/bin/hyprlock`, `/usr/bin/qs`, `/usr/bin/cava`, `/usr/bin/wayle`, `/usr/bin/kitty`, `/usr/bin/git` |

The local machine also used an independently built patched Hyprlock executable at `/home/corposlave/.local/opt/corposlave-hyprlock/hyprlock`. The executable and C++ patch source are **not in this captured archive**. The launcher references them. Do not assume a fresh Arch install can launch that custom binary.

**Version checks on a restore host:**

```bash
cat /etc/os-release
uname -r
hyprctl version
hyprlock --version
command -v qs cava wayle kitty hypridle wpctl grim slurp wl-copy fuzzel playerctl
```

The archive does not include a full `pacman -Q` lockfile or reproducible dependency pins. It is a host-specific source snapshot rather than a reproducible Arch image.
