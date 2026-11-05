# Workstation source snapshot

**Original source:** files exported from `/home/corposlave` on Arch Linux, 2026-11-05. These are the **working user configuration files**, preserved without refactoring.

- `config/` is mapped to `~/.config/`.
- `bin/` is mapped to `~/.local/bin/`.
- Machine-specific absolute paths remain intentionally present; this archive documents one particular workstation.
- No binary executables, proprietary Cyberpunk audio, game icons, wallpapers, sensitive browser profiles or unreviewed image/audio assets are included.

**Important gaps:** the KeyFX receiver and source of its compiled helper, the patched Hyprlock source/binary, certain logos/animation frames, the local splash sound, and the Kitty shell init hook are absent. See [status](../docs/STATUS.md).

For cautious local restoration see [installation](../docs/INSTALLATION.md) and `scripts/restore-snapshot.sh` (dry run by default).
