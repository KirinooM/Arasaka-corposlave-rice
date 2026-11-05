# Hyprlock Scramble v0.3 — original patch source

**Status:** Previously compiled and accepted by the owner on the Arch Linux work profile in November 2026. This package is the exact original build/patch recipe from that accepted iteration; the bundled `TESTING.md` is a **historical pre-test instruction** and therefore still says “not yet tested.” No compile or new lockscreen test was performed during this archive import.

## Behavior and implementation

- Targets the upstream [Hyprlock](https://github.com/hyprwm/hyprlock) tag **`v0.9.7`** only.
- `apply_scramble.py` alters `src/renderer/widgets/PasswordInputField.hpp` and `.cpp`, keeping PAM/authentication handling out of the patch.
- Each newly entered masked password slot displays *synthetic, unrelated* glyphs for ~700 ms, then displays the normal mask dot.
- The system `/usr/bin/hyprlock` stays untouched; `build.sh` creates a **user-local** binary at `~/.local/opt/corposlave-hyprlock/hyprlock`.
- The project's `workstation/bin/arasaka-lock` points to that locally built binary.

**This is cosmetic, experimental session-locker code, not an independently security-reviewed replacement.** Check a working TTY recovery path before building/testing; never treat killing the locker as a safe unlock method.

## Rebuild, only on the matching Arch setup

Review the scripts before execution. Do not run the build on an arbitrary newer Hyprlock release: its upstream source anchors differ.

```bash
hyprlock --version           # Must be 0.9.7
cd components/hyprlock-scramble-v0.3
bash ./build.sh
```

The build requires installed C++/CMake/pkg-config tools, Python 3, Git, and upstream Hyprlock dependencies. It downloads official upstream source code, applies a version-pinned source patch and builds a separate binary. **No packages are installed and no system files are overwritten.**

Once a safe TTY recovery path is verified, test the custom binary manually before using the existing `arasaka-lock` launcher:

```bash
~/.local/opt/corposlave-hyprlock/hyprlock --grace 0
```

Keep `/usr/bin/hyprlock` available as a fallback. Restore a backed-up lock wrapper if the custom locker fails; never change authentication semantics to get a decorative effect. For the original owner-approved launcher and idle integration see `../../docs/INSTALLATION.md`.

## Attribution and licensing

This repository contains the owner-specific **patch and build scripts**, not the full upstream Hyprlock codebase or binary. Hyprlock's upstream BSD-3-Clause license remains in force for its code. The project is unofficial and not affiliated with upstream.
