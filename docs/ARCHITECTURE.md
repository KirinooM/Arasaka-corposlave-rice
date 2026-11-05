# Architecture and behavior

## Isolation

The `corposlave` user is a separate Arch Linux work profile, with a distinct black-and-crimson visual identity from the personal desktop. Configuration changes target the work user's home directory unless they explicitly relate to the system display manager.

## Startup path

1. The system login manager starts the user's Hyprland session.
2. User-specific Hyprland configuration defines startup programs, Wayle/Quickshell components, rules and shortcuts.
3. `Super+Alt+V` starts or toggles the standalone Reactor Core on its named special workspace.
4. `Super+L` calls the `arasaka-lock` wrapper; hypridle calls the same wrapper for idle locking.
5. The wrapper starts the separately built Hyprlock with the existing work-profile `hyprlock.conf`.

These paths were established from the owner's terminal output and accepted tests. A full startup audit still requires the final live `hyprland.lua`.

## Reactor pipeline

```text
PipeWire output → CAVA frequency bins (60 updates/s)
                        ↓
               Quickshell / Qt Quick
                ↙                  ↘
        Reactive ring          Mirrored wave
                        ↓
      On-demand Hyprland special workspace
```

The current design intentionally uses efficient retained Qt Quick rendering instead of the large, repeatedly repainted Canvas used in the discarded v1.2. The translucent dark backdrop does not fade the crimson graphics.

## Authentication and animation

```text
User keystrokes → Hyprlock input/PAM logic (unchanged)
                       ↓
               Password display length
                       ↓
            700 ms fake glyph scrambling
                       ↓
                  Masked dots
```

The custom rendering code uses **decoy characters** based on the display length. It must not read, log, or draw the actual password. This is a cosmetic change and **not a security audit** of the custom build.

## External dependencies

Arch Linux, Hyprland, Hyprlock, Quickshell, CAVA, Qt Quick, PipeWire, and other installed programs are third-party software. This archive contains local customizations and patch scripts; those projects retain their own authorship and licenses.
