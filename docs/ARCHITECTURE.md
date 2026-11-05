# Architecture and behavior

## Separation of concerns

The `corposlave` account is a separate Arch Linux work profile. The environment is intentionally black/crimson with restrained white, independent of the personal desktop's configuration.

## Session overview

```text
System display manager → Work account login → Hyprland (Lua config)
                                                 │
                          ┌──────────────────────┼───────────────────┐
                          │                      │                   │
                   Wayle/Quickshell         Kitty + startup      Wallpaper/OSD
                   top bar/dashboard        greeting/scramble     + dock
                          │
              ┌───────────┼───────────────┐
              │           │               │
        Keyboard FX     Power controls  Audio display
        right toggle    and widgets     in dashboard

On demand: Super+Alt+V → Quickshell Reactor (special workspace)
Locking:   Super+L / hypridle → arasaka-lock → custom Hyprlock
```

The exact startup graph is **provisional** until the live `hyprland.lua`, Wayle/QML modules and launch scripts are exported and reviewed.

## Music Reactor v1.3

```text
PipeWire output → CAVA frequency bins (configured 60 updates/s)
                                  ↓
                        Quickshell / Qt Quick
                         ↙                ↘
                 Reactive ring        Mirrored wave
                                  ↓
                     Named special workspace
```

The final accepted reactor uses efficient rendering rather than the repeatedly repainted large Canvas used in the discarded v1.2. The smoked-glass background remains translucent; the crimson graphics remain vivid. Audio update rate is not an independently verified display frame rate.

## Keyboard FX v0.3

A right-island toggle enables/disables local typing sounds (startup OFF). The owner uses 19 alternative letter clips plus dedicated Enter, Space and Backspace audio, with visual OSD feedback.

The final event capture and audio playback implementation **has not been independently inspected**. No claims are made about input-device privileges, storage, network behavior or password filtering until its source is included. See [keyboard audio and security](KEYBOARD_AUDIO.md).

## Authentication and scramble

```text
User key input → Hyprlock authentication path (unchanged)
                     ↓
             Display password length
                     ↓
            700 ms fake-glyph scramble
                     ↓
                 Masked dots
```

The experimental rendering patch does not intentionally render the real password. This is a cosmetic change, not a third-party security audit. The system `/usr/bin/hyprlock` remains an important fallback.

## Upstream ownership

Arch Linux, Hyprland, Hyprlock, Quickshell, CAVA, Qt, PipeWire, Wayle and third-party themes/assets are external projects. Relevant licenses and redistributable assets must be reviewed before publication.
