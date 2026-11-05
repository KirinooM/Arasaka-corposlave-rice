# Recovered, accepted component source packages

This directory holds original **human-accepted final** source packages from the workstation's November 2026 development sessions. It is separate from the live file snapshot under `workstation/`.

- [`reactor-v1.3/`](reactor-v1.3/) — original v1.3 upgrade installer/rollback, `shell.qml` and `cava.conf`, verified to match the captured live files exactly. The original README was written before owner testing; see `ARCHIVE_NOTE.md` for the accepted-test provenance.
- [`hyprlock-scramble-v0.3/`](hyprlock-scramble-v0.3/) — original version-pinned Hyprlock source patch, user-local build script and historical testing guide. The owner subsequently confirmed this worked; no binary is redistributed.

Both packages are **host-specific** and should be examined before any build or install. Do not run them merely to view or archive the source. Other components are preserved as deployed in `../workstation/` while missing-file recovery continues. Discarded prototypes are not stored here.
