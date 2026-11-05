# User-accepted component source

This directory preserves reproducible or partially reproducible **accepted components**, separate from live file-path snapshots under `workstation/`.

| Component | Source available | Status |
| --- | --- | --- |
| [`reactor-v1.3/`](reactor-v1.3/) | Original accepted Quickshell/CAVA source and installation/rollback scripts | Owner-tested v1.3 |
| [`hyprlock-scramble-v0.3/`](hyprlock-scramble-v0.3/) | Original Python patch, build instructions and testing guide against upstream Hyprlock v0.9.7 | Owner-tested rendering; build on target required |
| [`keyboard-fx-v0.3/`](keyboard-fx-v0.3/) | **Recovered `receiver.py`, `sender.c`, toggle, original migration scripts**, tests, manual rebuild guide | Source recovered, service audio not independently played in this archive; proprietary recordings intentionally absent |

All scripts are host-specific: **Arch Linux**, Lua-configured Hyprland, user `corposlave`. Historical installers under `keyboard-fx-v0.3/historical/` are preserved as historical source, not as a complete turnkey bundle.

The `workstation/` snapshot takes precedence over older migration patches when paths or startup behavior differ. No superseded prototypes, game sounds or unreviewed credentials are included.
