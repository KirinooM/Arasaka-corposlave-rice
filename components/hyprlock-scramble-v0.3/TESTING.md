# Corposlave Lock Scramble v0.3 — experimental

This source patch is **not yet compiled or tested on your machine**. It targets official
Hyprlock `v0.9.7`, which must match `hyprlock --version` on your machine. It is **not**
a system package or replacement for the normal Hyprlock binary.

## Behavior

Each new masked password slot displays cycling fake glyphs (A, R, S, K, 0, 7,
X, 9, #, %, ?, Z, 3, &) for **700 milliseconds**, then reverts to the
existing Hyprlock dot. The real password characters are never used for rendering.
Deleting a character removes the slot. It does **not** change PAM, input events,
or authentication rules. The UI still shows password *length*, like Hyprlock's
usual dots. Screen-lock safety is unchanged only if this custom build operates
correctly; no untested locker should be considered secure.

The source modification is confined to `PasswordInputField.cpp` and
`PasswordInputField.hpp`. It uses cached glyph textures and requests redraws
about every 45ms while any fake glyph is active, rather than running continuously.

## Build (no sudo)

From a terminal in the normal logged-in desktop session:

```bash
cd ~/Downloads/corposlave-lock-scramble-v0.3
bash ./build.sh
```

`build.sh` checks version and build tools, clones the official source tag,
patches it, builds it, and places a separate binary at
`~/.local/opt/corposlave-hyprlock/hyprlock`. If a build dependency is missing,
it stops and shows the failure. It does not modify any system files or keybinds.

## Before testing (important)

1. **Verify you can log into a separate Linux TTY** with `Ctrl+Alt+F3` and return
   to the graphical session (`Ctrl+Alt+F1` or `F2`, depending on your system).
   Hyprlock uses Wayland's secure session-lock protocol; **killing or crashing a
   lock process may not safely unlock the session**. If recovery isn't verified,
   **do not test an experimental locker**.
2. Keep the original `/usr/bin/hyprlock` installed and unchanged.
3. Test while you are physically at the laptop, not remotely or before an
   urgent work session.

## First manual test

With a recoverable session and no existing lock window:

```bash
~/.local/opt/corposlave-hyprlock/hyprlock --grace 0
```

Type a short test password **for your own login** slowly and observe whether
fake glyphs change for 0.7 seconds then settle to masked dots. Check that you
can unlock normally. Repeat for incorrect passwords, backspace and rapid input.
Never paste your real password into a chat or a terminal command.

**Do not install a global override, change `Super+L`, or edit hypridle yet.**
After you confirm a successful unlock and acceptable performance, share the
output of:

```bash
rg -n 'hyprlock|lock_cmd' ~/.config/hypr ~/.config/hypridle* 2>/dev/null
```

We can then change only the exact lock commands in your configuration, with
backups and a one-command rollback. The system binary remains available.

## Uninstall / cleanup

Before activation, just remove the experimental binary:

```bash
rm -rf ~/.local/opt/corposlave-hyprlock
```

The original Hyprlock remains untouched.

Source: https://github.com/hyprwm/hyprlock (BSD-3-Clause).
