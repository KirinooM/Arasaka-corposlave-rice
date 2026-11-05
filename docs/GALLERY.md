# Visual gallery — CORPOSLAVE // ARASAKA WORKSTATION

**Eight screenshots from the owner's working Arch Linux / Hyprland installation, captured November 5, 2026.** The screenshots demonstrate actual accepted visual results, not renders of hypothetical features. File references point to preserved project sources in this repository.

> **Privacy and rights:** The dashboard image has its Wi-Fi SSID and Bluetooth device label redacted. Game/brand references, application icons, and visible music artwork remain the intellectual property of their respective owners. These screenshots document a private, unofficial fan-inspired configuration; no independent permission to redistribute third-party media is granted. See [IP and assets](IP_AND_ASSETS.md).

## 1. Desktop overview — Quickshell top islands

![Desktop overview: black and crimson wallpaper with Quickshell top islands](screenshots/desktop-overview.webp)

The working desktop shows the minimalist upper-left workspace/date island, central insignia, right-side device/media controls, and the overall black-and-crimson design. The right-side keyboard button is the [Keyboard FX](KEYBOARD_AUDIO.md) service toggle.

**Implementation:** [Main Quickshell bar and dashboard QML](../workstation/config/quickshell/corposlave/shell.qml) · [Hyprland startup and bindings](../workstation/config/hypr/hyprland.lua) · [Wayle theme](../workstation/config/wayle/themes/arasaka-crimson.toml).

**Architectural note:** The **visible bar is Quickshell**, not the optional Wayle bar. The Wayle bar is hidden by [Wayle configuration](../workstation/config/wayle/config.toml).

## 2. Control dashboard — workstation utilities

![Arasaka workstation control dashboard](screenshots/control-dashboard.webp)

A centralized work-control panel with Wi-Fi network selection, Bluetooth, brightness, power profile and Awake mode. Below, the media area exposes playback controls, live waveform, volume and output selection. The lower section handles locking, sleeping, signing out, restarting and shutdown.

**Implementation:** [Main dashboard QML](../workstation/config/quickshell/corposlave/shell.qml) · [Status helper](../workstation/config/quickshell/corposlave/status.sh) · [CAVA audio input](../workstation/config/quickshell/corposlave/cava.conf) · [Awake helper](../workstation/bin/arasaka-awake) · [Hyprland shortcut](../workstation/config/hypr/hyprland.lua).

**Shortcut:** `Super+Space`. **Privacy edit:** Only the SSID and paired device label were obscured in this documentation copy.

## 3. Reactor Core — audio-reactive visualization

![Reactor Core v1.3 standalone spectrum visualizer](screenshots/reactor-core.webp)

An optional separate Quickshell/CAVA overlay with concentric reactive rings, radial spectrum bars, mirrored waveform and music metadata. The final v1.3 build replaced earlier canvas-heavy versions for smoother operation at the owner's screen size.

**Implementation:** [Reactor QML](../workstation/config/quickshell/corposlave-reactor/shell.qml) · [CAVA configuration](../workstation/config/quickshell/corposlave-reactor/cava.conf) · [Toggle launcher](../workstation/bin/corposlave-reactor-toggle) · [Final package installer/rollback](../components/reactor-v1.3/).

**Shortcut:** `Super+Alt+V`. Album art and music details displayed here come from the running music player; the album cover is **not** bundled separately.

## 4. Dock and application index

![Arasaka Quickshell dock and browsable application index](screenshots/dock-app-index.webp)

The lower dock provides direct shortcuts to commonly used programs. Its **Apps** tile opens the categorized, scrollable application index with application icons and launch actions.

**Implementation:** [Dock QML](../workstation/config/quickshell/arasaka-dock/shell.qml) · [Dock icon files](../workstation/config/quickshell/arasaka-dock/icons/) · [Hyprland session startup](../workstation/config/hypr/hyprland.lua).

## 5. Kitty terminal — themed work session

![Kitty terminal with Arasaka border, header and greeting](screenshots/kitty-terminal.webp)

The terminal uses a custom black-and-crimson layout with a distinctive `ARASAKA // bash` title area and an animated work-session greeting. The terminal greeting uses the final 700 ms decoy-character scramble effect.

**Implementation:** [Kitty main configuration](../workstation/config/kitty/kitty.conf) · [Color theme](../workstation/config/kitty/arasaka-theme.conf) · [Layout](../workstation/config/kitty/arasaka-layout.conf) · [Finishing overrides](../workstation/config/kitty/arasaka-finish.conf) · [Greeting script](../workstation/bin/arasaka-welcome).

**Restore note:** The exact login-shell autostart hook is not yet part of the archived source. The script itself is preserved.

## 6. Clean desktop composition — wallpaper

![Clean desktop wallpaper without the interactive controls](screenshots/wallpaper-clean.webp)

The underlying red circuitry, corner detailing, thin frame elements and centered illuminated emblem, shown independently from the interactive desktop controls. This conveys the overall design language used throughout the workspace.

**Configuration reference:** [Wayle runtime and wallpaper references](../workstation/config/wayle/runtime.toml) · [Hyprland session configuration](../workstation/config/hypr/hyprland.lua) · [Visual-asset rights](../assets/ASSET_MANIFEST.md).

**Restore note:** The wallpaper source file stored in the owner's original local path is not included as a separate wallpaper asset; this image is a screenshot for documentation.

## 7. Screenshot decision dialog

![Arasaka screenshot save or discard dialog](screenshots/screenshot-dialog.webp)

After a selected region is copied to the clipboard, a compact Quickshell dialog offers **Save image** or **Discard file**. Discarding the file leaves the clipboard copy in place.

**Implementation:** [Screenshot helper](../workstation/bin/arasaka-screenshot) · [Choice-menu QML](../workstation/config/quickshell/arasaka-screenshot-menu/shell.qml) · [Print/F12 bindings](../workstation/config/hypr/hyprland.lua).

**Dependencies:** Grim, Slurp, wl-clipboard, Quickshell; Fuzzel provides a fallback selection menu if the QML menu cannot launch.

## 8. Screenshot confirmation notification

![Arasaka-branded screenshot copied notification](screenshots/screenshot-notification.webp)

The final confirmation toast displayed after a screenshot operation, using the work-profile notification styling. The content confirms that the screenshot was copied to the clipboard.

**Implementation:** [Screenshot helper](../workstation/bin/arasaka-screenshot) calls `notify-send`; notification rendering and appearance are provided by the user's installed notification environment. [Wayle configuration](../workstation/config/wayle/config.toml) documents related desktop settings but is not itself the notification implementation.

---

## What these images do — and do not — establish

They illustrate how the **owner's accepted installation looks** on this specific machine and date. They are not evidence of a clean installation, a security certification, or redistribution rights for third-party assets. The repository intentionally excludes the original game keyboard audio and other media whose reuse rights are not established.

For setup and recovery, start with the [installation guide](INSTALLATION.md), [file map](FILE_MAP.md) and [archive completeness status](STATUS.md).
