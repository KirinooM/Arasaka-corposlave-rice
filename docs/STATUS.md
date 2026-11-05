# Project status and completion criteria

_Last documentation update: 2026-11-05_

**Repository:** private; maintained only when essential repairs are required.

## Confirmed accepted behavior

| Item | Last accepted milestone | User feedback | Source availability |
| --- | --- | --- | --- |
| Music Reactor | v1.3 | Smooth, correctly sized; visualizer and mirrored wave accepted | Generated package exists in earlier project conversation; **source not yet committed** |
| Hyprlock decoy-character scramble | v0.3 | User confirmed real scramble working | Generated patch package exists in earlier project conversation; **source not yet committed** |
| Top bar | v0.5 | Accepted in earlier project work | Final live files pending |
| Dashboard | v0.6 | Accepted in earlier project work | Final live files pending |
| Hover dock | v0.2 | Accepted in earlier project work | Final live files pending |
| Keyboard FX | v0.3 | 22 Cyberpunk 2077 samples installed locally; right-island button, startup OFF, OSD | Implementation source pending; proprietary sound files excluded |
| Kitty greeting/scramble, splash and work themes | Working parts described in project | Specific final asset/config snapshot not inspected | Final live files pending |

These milestones describe **human acceptance**, not independent benchmarks or claims of full archival completeness.

## Source capture still needed

- Final `hyprland.lua`, Wayle/Quickshell bar, dashboard QML, CSS and any helper scripts.
- Dock v0.2 layout, icons/assets policy and application grid.
- Keyboard sound listener, selector, right-bar toggle, OSD and install scripts; include **code only**, not game sounds.
- Kitty configuration, startup script, greeting/scramble and dependency information.
- Splash/login/boot files, shader and media references with licensing checks.
- Actual Hyprlock configuration, final wrapper and hypridle settings; verify the code is the custom lock binary.
- Zen/Vesktop/Spicetify themes, wallpaper manager and startup launchers.
- A host-specific version manifest and step-by-step install/recovery commands.

## Earlier iterations explicitly excluded

Reactor v1/v1.1/v1.2 were superseded; v1.2 suffered clipping and poor performance. The Hyprlock dot-fade v0.2 did not implement the requested fake-character scramble. Historical `*.bak` files, logs and arbitrary `~/Downloads` contents are not considered source of truth.

## Completion condition

Mark the archival snapshot **complete** only when all current user-approved source files have been imported, checked for secrets, checked for third-party licensing, reviewed against the live desktop, and documented with actual installation commands. See [component catalog](COMPONENT_CATALOG.md) and [capture process](CAPTURE.md).
