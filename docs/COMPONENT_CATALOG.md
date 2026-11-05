# Component catalog

The table records which installed files were actually available from the uploaded 2026-11-05 capture.

| System | Captured files | Source status / important limitation |
| --- | --- | --- |
| Hyprland | `workstation/config/hypr/hyprland.lua`, `reactor.lua` | Complete submitted work-user Lua config; host/version-specific |
| Hypridle and lock | `hypridle.conf`, `hyprlock.conf`, `workstation/bin/arasaka-lock`, `arasaka-can-lock` | Custom Hyprlock source/binary and logo not captured |
| Quickshell top bar + dashboard | `workstation/config/quickshell/corposlave/shell.qml`, `cava.conf`, `status.sh` | QML source captured; logo, glitch animation frames and glitch sound not captured |
| Wayle | Config, runtime, SCSS placeholder, palette and schema helper | Wayle bar is hidden; wallpaper files external |
| Dock | `workstation/config/quickshell/arasaka-dock/shell.qml` | Dock icon PNG/SVG files excluded pending rights review |
| Splash | `workstation/config/quickshell/arasaka-splash/shell.qml` | Logo excluded |
| Reactor | `corposlave-reactor/shell.qml`, `cava.conf`, `reactor.lua`, toggle wrapper | Accepted v1.3; source snapshot captured |
| Screenshots | Screenshot helper and Quickshell selection menu | Requires Grim, Slurp, clipboard tools, Quickshell, Fuzzel fallback |
| Kitty | Main config and 3 named includes; `arasaka-welcome` | 700 ms terminal greeting script captured; shell autostart hook unverified |
| Awake | User service and `arasaka-awake`/`arasaka-can-lock` | Source captured; activated by dashboard |
| Keyboard FX | Hyprland event hook, user service, helper, QML top-bar button | **Receiver Python and compiled-sender source missing; game audio excluded** |
| Spotify/Spicetify | StarryNight-Arasaka CSS/JS/INI + license | MIT derivative; upstream attribution retained |
| Zen Browser | — | Custom CSS source not provided |
| Vesktop | — | QuickCSS source not provided |
| System SDDM | — | System-level login-manager files not provided |

This archive deliberately omits old backup versions. It retains the final on-device source text and clearly documents gaps rather than filling them with guessed code.

Related: [installation](INSTALLATION.md), [status](STATUS.md), [file map](FILE_MAP.md), [IP policy](IP_AND_ASSETS.md).
