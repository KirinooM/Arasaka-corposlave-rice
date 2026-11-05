# Reactor v1.3 — original final installer package

The five companion files in this directory are recovered from the original final **v1.3** archive used during the November 2026 workstation build.

**Verified consistency:** The packaged `shell.qml` and `cava.conf` were compared byte-for-byte against the actual exported work-profile files in `workstation/config/quickshell/corposlave-reactor/` and matched. The owner's previous acceptance test reported smooth operation and correct sizing. The historical package README still says “not tested,” reflecting its state **before** the owner's later acceptance; treat that sentence as superseded.

`install.sh` is an **upgrade** script for an already-installed Reactor, not a from-scratch installer: it requires existing `~/.config/quickshell/corposlave-reactor/{shell.qml,cava.conf}` and `~/.config/hypr/reactor.lua` and writes a timestamped backup before replacing them. `rollback.sh` restores the exact backup directory.

On the same Arch/Hyprland Lua environment, review the source and commands in `README.md` and `../../docs/INSTALLATION.md`. **Do not run this script merely to archive the sources.**
