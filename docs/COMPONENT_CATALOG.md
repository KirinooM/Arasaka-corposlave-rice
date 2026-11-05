# Component catalog and source-of-truth checklist

This is an **inventory of the complete workstation**, not a claim that each file is currently in this repository. The laptop's current `corposlave` configuration is the authoritative source. Older chat-provided ZIPs or screenshots must not silently replace newer live versions.

| Subsystem | Last accepted milestone | Expected capture | Reproduction notes |
| --- | --- | --- | --- |
| Hyprland session | Current Lua config | `~/.config/hypr/hyprland.lua`, related required includes | Startup ordering, bind definitions, float/window rules, monitor handling |
| Top bar (Wayle/Quickshell) | Bar v0.5 | Final Wayle/Quickshell bar configuration, QML, styling/CSS and resources | Black/crimson islands; verify right-island toggles and that no upstream files are falsely attributed |
| Dashboard | Dashboard v0.6 | Full final QML modules, stylesheet/theme and any custom helper scripts | Audio visualizer, power actions, quick toggles |
| Application dock | Dock v0.2 | Dock QML/scripts, icons actually redistributable, launcher config | Bottom-centered hover activation (3 px trigger), app-grid integration |
| Keyboard FX | KeyFX v0.3 | Player, listener, toggle wrapper, bar hook, OSD integration, sample manifest | 19 randomized letter samples plus Enter/Space/Backspace; **exclude source-game recordings** |
| Kitty | Final installed config | `kitty.conf`, imported Kitty configs, startup greeting/script, any text scrambling logic | Explain startup path, original settings, fonts and script dependencies |
| Splash / boot / login | Final work-profile presentation | Splash launcher, optional shader/video metadata, SDDM/theme configuration where applicable | Distinguish login manager from a session startup animation; review copyrighted media |
| Music Reactor | v1.3 accepted | Final `shell.qml`, `cava.conf`, toggle script and reactor window rule | Named special workspace; `Super+Alt+V`; keep efficient renderer |
| Lock screen | Scramble v0.3 accepted | Custom Hyprlock source patch/build scripts, `hyprlock.conf`, `arasaka-lock`, `hypridle.conf` | 700 ms fake-glyph scramble then masked dots, keep PAM intact |
| Zen Browser | Final work profile styling | Only explicit theme files and CSS (not browser profile/database) | No cookies, extensions' secrets, saved passwords or employer account data |
| Vesktop/Vencord | Arasaka CSS adaptation | Final user-approved QuickCSS and install notes | External theme license/attribution review |
| Spotify/Spicetify | Arasaka adaptation | Final theme overrides and safe installer code | Attribute StarryNight upstream; no proprietary Spotify assets |
| Wallpaper / OSD / utilities | Current work session | Theme references, OSD config, background commands and non-private original assets | Exclude personal art if licensing is not clear |
| SDDM / login manager | Installed configuration | Non-secret theme source and active configuration references | System-level files may require separately authorized export |

## What is actually preserved

At this stage, documentation and local-only capture utilities are committed. Reactor v1.3 and Hyprlock scramble v0.3 source packages are available from the original project session but still require importing into this repository. Other entries are **pending review and export**, not missing because they were intentionally removed.

## Validation checklist for the eventual full snapshot

- Log into `corposlave` and verify bar/dashboard/dock appearance.
- Verify right-island keyboard FX toggle, default-off startup, and OSD; confirm it never records typed text or sends events over a network.
- Verify Kitty startup script and work-account splash occur at the intended stage.
- Verify `Super+Alt+V` opens the smooth Reactor v1.3 without manual terminal commands.
- Verify `Super+L` and idle locking use the same custom Hyprlock and successfully unlock.
- Export a sanitized dependency/version manifest and command history relevant to installation, **not an entire shell history**.
- Audit every staged file for credentials, account information, private paths and third-party assets before committing.

A screenshot is useful evidence of appearance, but not a substitute for source files or a security audit.
