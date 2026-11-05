# CORPOSLAVE // ARASAKA WORKSTATION

**A human-directed, AI-assisted Arch Linux / Hyprland workstation configuration archive.**

> **PERSONAL DOCUMENTATION • AS-IS • MAINTENANCE ONLY WHEN NECESSARY**  
> This repository records one specific Arch Linux work-user environment. It is **not** a distribution, supported dotfiles framework, universal installer, or promise of compatibility with future Arch updates. Changes are made only when necessary to repair or preserve the installation.

**Status:** Source snapshot imported from the owner's working `corposlave` user profile on **2026-11-05**. Original visual assets and the keyboard-FX receiver/sender source were recovered and added after the initial snapshot. **Original game audio remains deliberately excluded**; other local dependencies are still missing, so this is not a complete cold restore. The original Hyprlock v0.9.7 patch and build scripts are preserved under `components/`. [Read the exact status](docs/STATUS.md).

**Disclosure:** **AI-assisted implementation, human-directed design and validation.** The project owner defined the functional requirements, Arasaka-inspired aesthetics, constraints, and acceptance tests. OpenAI ChatGPT (GPT-6) assisted with code, scripting, troubleshooting, documentation, and iteration. The owner tested and approved working versions on the target machine. [Detailed provenance](docs/PROVENANCE.md).

**Unofficial fan work:** This is an unofficial fan work and is not approved or endorsed by **CD PROJEKT RED**. *Cyberpunk 2077*, Arasaka, their trademarks, designs, sounds, and other assets remain with their respective owners. No extracted game audio is distributed. Original fan-made visuals are preserved in the **private** archive, subject to the third-party rights cautions in the asset manifest.

## Visual preview

A documented snapshot of the running **Corposlave** work profile on Arch Linux. Screenshots are examples of the owner's installed configuration, not a promise of an identical appearance on other systems.

![Corposlave desktop with custom top bar and red-on-black wallpaper](docs/screenshots/desktop-overview.webp)

*Desktop overview — Quickshell's custom top islands over the Arasaka-inspired wallpaper.*

| Control dashboard | Reactor Core v1.3 |
| :---: | :---: |
| [![Arasaka control dashboard with utilities, media and session controls](docs/screenshots/control-dashboard.webp)](docs/GALLERY.md) | [![Arasaka audio reactor with radial spectrum and mirrored waveform](docs/screenshots/reactor-core.webp)](docs/GALLERY.md) |
| **Dashboard** — device control, media, audio, and session actions. | **Reactor** — on-demand Quickshell/CAVA visualizer. |
| **Dock and application index** | **Kitty terminal** |
| [![Custom application dock and browsable application index](docs/screenshots/dock-app-index.webp)](docs/GALLERY.md) | [![Arasaka-themed Kitty terminal and startup greeting](docs/screenshots/kitty-terminal.webp)](docs/GALLERY.md) |
| **Dock** — launch shortcuts and application browser. | **Terminal** — custom chrome, layout and greeting. |

**[Explore all eight annotated screenshots and their source files →](docs/GALLERY.md)**

> For privacy, the displayed Wi-Fi network and Bluetooth device names were redacted from the dashboard screenshot. Other screenshots preserve their original appearance. Images are documentation of an unofficial fan-inspired workstation, not separate assets licensed for reuse.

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
| **Keyboard FX** | Bar toggle for locally played Cyberpunk 2077 typing sounds | Event hook, user service, **receiver and C sender source recovered**, plus toggle; original game audio excluded |
| **Screenshots** | Quickshell choice menu + Grim/Slurp clipboard | [`workstation/bin/arasaka-screenshot`](workstation/bin/arasaka-screenshot) |
| **Spotify** | StarryNight-Arasaka Spicetify adaptation | [`workstation/config/spicetify`](workstation/config/spicetify); MIT upstream attribution |

**Important implementation detail:** the bar visible on-screen is authored in **Quickshell**. The separate Wayle bar is currently disabled in `wayle/config.toml`; Wayle remains in use for other desktop features. Do not start two competing bars when reconstructing this installation.

## Repository organization

```text
.
├── README.md
├── CHANGELOG.md
├── docs/
│   ├── GALLERY.md                 # Eight annotated screenshots and code references
│   ├── screenshots/              # Optimized documentation images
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
├── components/            # Reactor v1.3, Hyprlock v0.3, KeyFX v0.3 actual source & docs
├── themes/                # Style-related notes and optional future additions
└── assets/                # Fan-asset manifest and redistribution cautions; game audio excluded
```

Files under `workstation/config/` map to `~/.config/`. Files under `workstation/bin/` map to `~/.local/bin/`. Thus the repository is browsable by subsystem and is also suitable for a careful file-by-file restore. This archive preserves the **real accepted files**, rather than rewriting or generalizing them during capture.

## Documentation and installation

Start with the **[Installation and recovery guide](docs/INSTALLATION.md)** and **[file/path map](docs/FILE_MAP.md)**. The restored configuration may not work until local assets, package dependencies, system services and account-specific paths are supplied.

- [Annotated screenshot gallery and implementation links](docs/GALLERY.md)
- [System details and tested baseline](docs/HOST.md)
- [Component inventory and outstanding work](docs/COMPONENT_CATALOG.md)
- [Architecture, launch flow and keyboard shortcuts](docs/ARCHITECTURE.md)
- [Keyboard sound system and security considerations](docs/KEYBOARD_AUDIO.md)
- [Media rights and attribution](docs/IP_AND_ASSETS.md)
- [Security](docs/SECURITY.md)
- [Authorship and verification](docs/PROVENANCE.md)
- [Snapshot completeness](docs/STATUS.md)

## Security and third-party assets

The keyboard sound effect is **not a security feature**: the Hyprland Lua callback inspects keyboard key events and publishes four categories of events. Turning the *sound service* off **does not disable the compositor callback**; it disables sound processing. The recovered receiver/sender code does not intentionally log literal typed text or send it online, but event categories and timing may be sensitive. Read [keyboard security details](docs/KEYBOARD_AUDIO.md) before enabling or adapting it.

The original locally used **22 Cyberpunk 2077 / Opera GX sound recordings** are intentionally excluded. Users must supply licensed **48 kHz mono 16-bit WAV** recordings matching `letter_*.wav` (19 clips), `enter.wav`, `space.wav` and `backspace.wav`; the code and exact mapping are now documented. The original **custom dock icons, 12 glitch frames, and neon Arasaka-style logos** are preserved in this *private fan-work* archive, with explicit rights cautions before public sharing. The dashboard `glitch.wav` and external wallpapers remain missing. See [asset manifest](assets/ASSET_MANIFEST.md).

## Maintenance policy

This is a personal, **best-effort historical archive**. No compatibility guarantee, planned releases, issue support, or automatic updates. Changes are made only for necessary repairs or to finish documenting the known-good build.

## Archival gaps remaining

The keyboard FX receiver/sender source and the custom dashboard/dock/splash visual assets have now been archived at their verified paths. The original **game audio remains excluded**. Remaining gaps include the dashboard `glitch.wav`, wallpaper files located outside the captured directory, Kitty shell autostart hook, system-level SDDM/login configuration, and independently verified final Zen/Vesktop CSS. Do not use historical installers as if they were tested generic deployment tools. See [capture instructions](docs/CAPTURE.md) and the [current status](docs/STATUS.md).
