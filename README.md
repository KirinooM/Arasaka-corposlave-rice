# CORPOSLAVE // ARASAKA WORKSTATION

**Private, personal Arch Linux / Hyprland workstation configuration archive.**

> **PROJECT STATUS — DOCUMENTATION ARCHIVE / MAINTENANCE AS NEEDED**  
> This repository documents one specific Arch Linux installation and its `corposlave` work profile. It is not an officially supported theme, a general-purpose installer, or a compatibility guarantee. There is **no planned release cadence**; updates are expected only when a component breaks or a necessary change is made.

**Authorship:** AI-assisted implementation, human-directed design and validation. The human owner led the requirements, visual design, testing and acceptance decisions; OpenAI ChatGPT (GPT-6) assisted with scripting, implementation, troubleshooting and documentation. See [authorship and methodology](docs/PROVENANCE.md).

**Affiliation:** This is an independent, unofficial fan-inspired workstation. **This is an unofficial fan work and is not approved or endorsed by CD PROJEKT RED.** Cyberpunk 2077 and related names, artwork and sounds belong to their respective rights holders.

## Overview

A black-and-crimson, Arasaka-inspired working environment using Arch Linux, Hyprland, Wayle/Quickshell and separately maintained user-local tools. White is used sparingly for readability. Corposlave is an independent work account, distinct from the personal desktop.

### Component inventory

| Area | Final accepted design | Repository status |
| --- | --- | --- |
| Wayle / Quickshell bar | v0.5 — top islands, interactive controls | **Live configuration export pending** |
| Wayle dashboard | v0.6 — customized dashboard with audio visualizer | **Live configuration export pending** |
| Hover dock / application launcher | v0.2 — bottom-center dock and app grid | **Live configuration export pending** |
| Keyboard sound FX | v0.3 — right-island toggle, normally off, Cyberpunk-inspired sounds, OSD | **Source export pending; game audio intentionally excluded** |
| Kitty terminal | Theme, startup greeting / scrambling animation | **Final scripts and CSS/config export pending** |
| Splash / login presentation | Work-account Arasaka splash/appearance | **Final settings and assets export pending** |
| Reactor Core | **v1.3 — owner-tested** | Source package available from project session; **not yet imported to repo** |
| Hyprlock Scramble | **v0.3 — owner-tested** | Source package available from project session; **not yet imported to repo** |
| Hyprland shortcuts, hypridle and lock wrapper | Core behavior identified from machine output | **Full final config export pending** |
| Zen Browser, Vesktop and Spicetify styling | Black/crimson visual adaptations | **Final CSS/scripts export and rights review pending** |
| Wallpaper, OSD, status utilities, session startup | Part of work-profile customization | **Final inventory pending** |

**A component described here is not necessarily included as source code yet.** See the authoritative [component catalog](docs/COMPONENT_CATALOG.md) and [snapshot status](docs/STATUS.md) before attempting installation.

## Repository layout

```text
.
├── components/          # Accepted component source (added only after review)
├── themes/              # CSS, QML styling, Kitty/Zen/Vesktop/Spotify notes
├── assets/              # Asset policy; protected game sounds excluded
├── docs/
│   ├── COMPONENT_CATALOG.md
│   ├── ARCHITECTURE.md
│   ├── INSTALLATION.md
│   ├── KEYBOARD_AUDIO.md
│   ├── IP_AND_ASSETS.md
│   ├── SECURITY.md
│   ├── CAPTURE.md
│   ├── STATUS.md
│   └── PROVENANCE.md
├── scripts/             # Local-only discovery, snapshot and import helpers
├── CHANGELOG.md
└── .gitignore
```

## Documentation

[Installation and rollback](docs/INSTALLATION.md) · [Component catalog](docs/COMPONENT_CATALOG.md) · [Architecture](docs/ARCHITECTURE.md) · [Keyboard audio and privacy](docs/KEYBOARD_AUDIO.md) · [Rights and assets](docs/IP_AND_ASSETS.md) · [Local capture procedure](docs/CAPTURE.md) · [Security](docs/SECURITY.md) · [Status](docs/STATUS.md) · [Authorship](docs/PROVENANCE.md)

## Why there are no game sound files here

The owner uses **22 Cyberpunk 2077 keyboard audio samples locally**, consisting of 19 randomized letter sounds and separate Enter, Space, and Backspace samples. Because redistribution rights for extracted game audio have not been established, this repository will document the code and file mapping **but not include those sound recordings**. A user must supply **lawfully obtained and appropriately licensed** sounds and either match the expected filenames and directory or edit the local audio mapping. See [Keyboard Audio](docs/KEYBOARD_AUDIO.md) and [IP and assets](docs/IP_AND_ASSETS.md).

The keyboard-audio component observes keyboard input events when enabled. This has **security and privacy implications**, particularly for password entry and work credentials. The current implementation must be reviewed before claiming it collects no sensitive information.

## Reproducibility, access and maintenance

The target host is Arch Linux (rolling release) using a **Lua-configured Hyprland setup**. Hardware, display scaling, installed package versions and user-specific paths matter. The custom lock patch was built against **Hyprlock v0.9.7**. This is a record of one machine, not a one-click restore.

This repository is **private**. Access is provided only through explicit GitHub collaborator invitations. Private visibility is not a license to republish proprietary assets or confidential work information.

**Maintenance:** as-is, with updates only when needed for repairs or essential changes. No feature roadmap, support obligation or cross-version testing is promised.
