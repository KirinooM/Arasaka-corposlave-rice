# CORPOSLAVE // ARASAKA WORKSTATION

**A human-directed, AI-assisted Arch Linux / Hyprland workstation configuration archive.**

> **PERSONAL DOCUMENTATION • AS-IS • MAINTENANCE ONLY WHEN NECESSARY**  
> This repository records one specific Arch Linux work-user environment. It is **not** a distribution, supported dotfiles framework, universal installer, or promise of compatibility with future Arch updates. Changes are made only when necessary to repair or preserve the installation.

**Status:** Source snapshot imported from the owner's working `corposlave` user profile on **2026-11-05**. Several original visual/audio assets and parts of the keyboard-FX source chain are **not yet included**, so this is not a complete cold restore. The original Hyprlock v0.9.7 patch and build scripts are preserved under `components/`. [Read the exact status](docs/STATUS.md).

**Disclosure:** **AI-assisted implementation, human-directed design and validation.** The project owner defined the functional requirements, Arasaka-inspired aesthetics, constraints, and acceptance tests. OpenAI ChatGPT (GPT-6) assisted with code, scripting, troubleshooting, documentation, and iteration. The owner tested and approved working versions on the target machine. [Detailed provenance](docs/PROVENANCE.md).

**Unofficial fan work:** This is an unofficial fan work and is not approved or endorsed by **CD PROJEKT RED**. *Cyberpunk 2077*, Arasaka, their trademarks, designs, sounds, and other assets remain with their respective owners. No extracted game audio or unlicensed artwork is distributed in this repository.

## The workstation

| Area | Working configuration | Source in this repository |
| --- | --- | --- |
| **Hyprland** | Lua-configured 0.57.1, work-account startup and bindings | [`workstation/config/hypr`](workstation/config/hypr) |
| **Top islands + dashboard** | Quickshell dashboard v0.6 with custom top bar, Wi-Fi, Bluetooth, media, volume, power, Awake toggle | [`workstation/config/quickshell/corposlave`](workstation/config/quickshell/corposlave) |
| **Wayle** | Runtime settings, crimson palette, OSD and wallpaper | [`workstation/config/wayle`](workstation/config/wayle) |
| **Dock** | Quickshell dock v0.2 | [`workstation/config/quickshell/arasaka-dock`](workstation/config/quickshell/arasaka-dock) |
| **Startup splash** | Quickshell brand-inspired intro animation | [`workstation/config/quickshell/arasaka-splash`](workstation/config/quickshell/arasaka-splash) |
| **Terminal** | Kitty theme/layout plus 700 ms greeting scramble | [`workstation/config/kitty`](workstation/config/kitty), [`workstation/bin/arasaka-welcome`](workstation/bin/arasaka-welcome) |
| **Reactor** | Accepted v1.3 standalone Quickshell/CAVA reactive visualizer | [`workstation/config/quickshell/corposlave-reactor`](workstation/config/quickshell/corposlave-reactor) |
| **Lockscreen** | Hyprlock styling plus owner-built v0.9.7 fake-character scramble | [`workstation/config/hypr/hyprlock.conf`](workstation/config/hypr/hyprlock.conf); [patch source now archived](components/hyprlock-scramble-v0.3); user-local binary not shipped |
| **Keyboard FX** | Bar toggle for locally played Cyberpunk 2077 typing sounds | Event hook, service definition and toggle scripts included; **receiver, sender source, recordings absent** |
| **Screenshots** | Quickshell choice menu + Grim/Slurp clipboard | [`workstation/bin/arasaka-screenshot`](workstation/bin/arasaka-screenshot) |
| **Spotify** | StarryNight-Arasaka Spicetify adaptation | [`workstation/config/spicetify`](workstation/config/spicetify); MIT upstream attribution |

**Important implementation detail:** the bar visible on-screen is authored in **Quickshell**. The separate Wayle bar is currently disabled in `wayle/config.toml`; Wayle remains in use for other desktop features. Do not start two competing bars when reconstructing this installation.

## Repository organization

```text
.
├── README.md
├── CHANGELOG.md
├── docs/
│   ├── ARCHITECTURE.md
│   ├── COMPONENT_CATALOG.md
│   ├── FILE_MAP.md
│   ├── HOST.md
│   ├── INSTALLATION.md
│   ├── KEYBOARD_AUDIO.md
│   ├── IP_AND_ASSETS.md
│   ├── PROVENANCE.md
│   ├── SECURITY.md
│   └── STATUS.md
├── scripts/               # Safe inventory and capture tools, not automatic deployment
├── workstation/
│   ├── bin/               # Executable helper scripts from ~/.local/bin
│   └── config/
│       ├── hypr/
│       ├── kitty/
│       ├── quickshell/
│       │   ├── corposlave/               # Main top bar + dashboard
│       │   ├── arasaka-dock/
│       │   ├── arasaka-splash/
│       │   ├── arasaka-screenshot-menu/
│       │   └── corposlave-reactor/
│       ├── spicetify/
│       ├── systemd/user/
│       └── wayle/
├── components/            # Recovered v1.3 Reactor installer and v0.3 Hyprlock source patch
├── themes/                # Style-related notes and optional future additions
└── assets/                # Rights policy only; proprietary media excluded
```

Files under `workstation/config/` map to `~/.config/`. Files under `workstation/bin/` map to `~/.local/bin/`. Thus the repository is browsable by subsystem and is also suitable for a careful file-by-file restore. This archive preserves the **real accepted files**, rather than rewriting or generalizing them during capture.

## Documentation and installation

Start with the **[Installation and recovery guide](docs/INSTALLATION.md)** and **[file/path map](docs/FILE_MAP.md)**. The restored configuration may not work until local assets, package dependencies, system services and account-specific paths are supplied.

- [System details and tested baseline](docs/HOST.md)
- [Component inventory and outstanding work](docs/COMPONENT_CATALOG.md)
- [Architecture, launch flow and keyboard shortcuts](docs/ARCHITECTURE.md)
- [Keyboard sound system and security considerations](docs/KEYBOARD_AUDIO.md)
- [Media rights and attribution](docs/IP_AND_ASSETS.md)
- [Security](docs/SECURITY.md)
- [Authorship and verification](docs/PROVENANCE.md)
- [Snapshot completeness](docs/STATUS.md)

## Security and third-party assets

The keyboard sound effect is **not a security feature**: the Hyprland Lua callback inspects keyboard key events and publishes four categories of events. Turning the *sound service* off **does not disable the compositor callback**; it disables sound processing. The callback does not intentionally transmit literal text, but category timing may be sensitive. Read [keyboard security details](docs/KEYBOARD_AUDIO.md) before enabling or adapting it.

The original locally used **22 Cyberpunk 2077 sound recordings** are intentionally excluded. This repository publishes implementation/configuration only; users need suitably licensed audio and must align their filenames/paths with the eventual completed receiver configuration. Original logos, dock icons, glitch frames, and the dashboard glitch sound were also excluded from this code-only snapshot pending a separate licensing review.

## Maintenance policy

This is a personal, **best-effort historical archive**. No compatibility guarantee, planned releases, issue support, or automatic updates. Changes are made only for necessary repairs or to finish documenting the known-good build.

## Completing the remaining source and visual review

On the original `corposlave` account, update your local clone, then run `bash scripts/collect-missing-components.sh` to create **local-only** review bundles for the missing keyboard receiver/source and visual assets. It does not collect Cyberpunk sound recordings or send anything to GitHub. See [capture instructions](docs/CAPTURE.md).
