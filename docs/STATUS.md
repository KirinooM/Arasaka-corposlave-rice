# Snapshot status

_Last reviewed: 2026-11-05_

This archive distinguishes **verified final components** from files that are merely described in chat. It does not present unfinished iterations as current configuration.

| Component | Status | Authoritative source |
| --- | --- | --- |
| Music Reactor Core v1.3 | **Owner-tested; source recovered** | `corposlave-reactor-v1.3.zip` generated in the project session |
| 700 ms Hyprlock Scramble v0.3 | **Owner-tested; patch source recovered** | `corposlave-lock-scramble-v0.3.zip` generated in the project session |
| `arasaka-lock` launcher | **Owner-confirmed content; final one-line modification described** | On-device `~/.local/bin/arasaka-lock` |
| `hypridle.conf` | **Owner-confirmed lock_cmd; full file pending** | On-device `~/.config/hypr/hypridle.conf` |
| `hyprland.lua` | **Super+L bind confirmed; full final file pending** | On-device `~/.config/hypr/hyprland.lua` |
| Reactor toggle and reactor window rule | **Installed and working; final on-device file snapshot pending** | `~/.local/bin/corposlave-reactor-toggle`, `~/.config/hypr/reactor.lua` |
| Wayle / Quickshell dashboard | **Reported working; final file snapshot pending** | On-device configs |
| Zen Browser customization | **Reported working; final file snapshot pending** | On-device theme/config (exclude browser profiles and credentials) |
| Dock, wallpaper manager, launcher, Kitty, system styling | **Reported in project discussions; final file snapshot pending** | On-device configs |
| SDDM / graphical login | **Final file snapshot pending** | May require privileged access; do not assume user-local export contains it |

## Excluded from the final snapshot

- Reactor v1.0, v1.1, v1.2: superseded; v1.2 was slow and clipped at the laptop's display scale.
- Hyprlock input-dot v0.2: did **not** reproduce the requested scramble effect.
- Historical `*.bak`, temporary logs, screenshots containing private work information, browser cookies, authentication data and machine-specific secrets.

## Next step

Run the local-only [capture script](../scripts/capture-workstation.sh) in the `corposlave` session. Review the staged files *before* uploading them. A private repository is not a substitute for secret scanning or human review.
