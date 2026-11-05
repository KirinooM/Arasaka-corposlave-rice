# CORPOSLAVE // ARASAKA WORKSTATION

**A personal Arch Linux + Hyprland workstation configuration archive.**

> **STATUS: Personal documentation / limited maintenance.** This project documents one specific Arch Linux installation and its `corposlave` work profile. It is **not** a general-purpose distribution, supported installer, or compatibility promise. Changes are expected **only when something breaks or a necessary repair is required**.

**Visibility:** Private repository. Access is controlled by GitHub invitations; possession of a link does not grant access.

## Overview

An Arasaka-inspired, black-and-crimson work environment built around Arch Linux, Hyprland, Wayle/Quickshell, and user-local customizations. The aesthetic is a fan-made reference to the *Cyberpunk* universe, not an official Arasaka or CD PROJEKT RED project.

### Confirmed working components

| Component | Final tested version | Function |
| --- | --- | --- |
| Reactor Core | **v1.3** | On-demand Quickshell/CAVA music visualizer; adaptive window sizing, mirrored spectrum wave, reactive crimson ring, translucent glass. Shortcut: **Super+Alt+V**. |
| Scramble Lock | **v0.3** | Custom Hyprlock password-field rendering: 700 ms of fake-symbol scrambling per typed slot, then normal masked dots. Authentication remains Hyprlock/PAM. |
| Lock launcher | Existing local `arasaka-lock` | **Super+L** and hypridle call the same script, which was switched to the custom user-local Hyprlock binary. |

The user reported that Reactor v1.3 was smooth and correctly sized, and that the custom lock scrambling worked. These are **observed user acceptance tests**, not independent benchmarks or security certification.

### Other workstation elements

The wider work profile includes a Wayle/Quickshell dashboard, Zen Browser theming, a dock, Kitty terminal styling, music/browser themes, Hyprland keybindings, wallpaper/login appearance, and startup behavior. **The final on-device files for these are not yet present in this repository.** They will not be reconstructed from memory or published as verified source. See [Snapshot status](docs/STATUS.md) and [Capture procedure](docs/CAPTURE.md).

## Repository guide

- [Installation and recovery](docs/INSTALLATION.md)
- [System and component architecture](docs/ARCHITECTURE.md)
- [Configuration capture / contribution procedure](docs/CAPTURE.md)
- [Privacy and security](docs/SECURITY.md)
- [AI-assisted development and authorship](docs/PROVENANCE.md)
- [Snapshot status and outstanding files](docs/STATUS.md)
- [Change log](CHANGELOG.md)

## Reproducibility

This is a **host-specific record**, not a one-command restore. Arch Linux is rolling-release; package versions, the Hyprland Lua dispatcher interface, display scaling, and Hyprlock APIs may differ on other installations. The custom Hyprlock patch specifically targets **upstream Hyprlock v0.9.7**. Verify version compatibility before building or deploying.

The final component source packages from the November 2026 sessions are staged separately for preservation. Other configuration snapshots require review and export from the actual `corposlave` home directory.

## Development disclosure

**AI-assisted implementation, human-directed design and validation.** The human project owner defined the goals, aesthetics, functional constraints, and acceptance criteria; OpenAI ChatGPT (GPT-6) assisted with code generation, documentation, troubleshooting, and iterations. Working behavior was verified by the owner on their own machine. See [provenance](docs/PROVENANCE.md) for the complete disclosure.

## Maintenance and reuse

Archived **as-is**, with no guaranteed updates, support, or cross-system compatibility. Upstream components remain governed by their respective licenses. No license to redistribute unrelated proprietary artwork or trademarks is implied. This repository is not affiliated with the owners of the Arasaka/Cyberpunk intellectual property.
