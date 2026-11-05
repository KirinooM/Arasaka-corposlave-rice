# Archival completeness

**Source snapshot captured:** 2026-11-05. **State:** Reviewed code snapshot, not yet a full disaster-recovery image.

## Captured as actual files

- Hyprland Lua work-session config, Hypridle, Hyprlock theme config, Reactor window rule.
- Quickshell main top-bar/dashboard QML, status helper, CAVA config.
- Quickshell dock QML, splash QML, screenshot choice menu.
- Standalone Reactor v1.3 QML, CAVA and on-demand toggle script.
- Wayle config, runtime, crimson color palette and SCSS override.
- Kitty main and themed include files; 700 ms scramble-greeting Python script.
- Awake-mode and keyboard-FX systemd service descriptions, awake helpers, keyfx toggler, lock wrapper, screenshot helper.
- Spicetify StarryNight-Arasaka `color.ini`, `user.css`, `theme.js`; upstream MIT license and attribution.

**Total: 33 text-based config/script files** copied from the uploaded November 5 archive. Each file is preserved without changing its executable behavior or content.

## Intentionally excluded or still missing

| Requirement | Why missing | Restore impact |
| --- | --- | --- |
| Original 22 Cyberpunk 2077 typing audio recordings | Protected third-party audio; redistribution rights not verified | Keyboard audio receiver needs separately licensed/local files |
| `~/.local/share/arasaka-keyfx/receiver.py` | Outside original capture allowlist | Keyboard FX service cannot start on a fresh install |
| `~/.local/bin/arasaka-keyfx-send` **source** | Captured file is a compiled ELF; no C/C++ source in upload | Event sender not rebuildable from repository; compiled binary deliberately excluded |
| Custom Hyprlock v0.9.7 C++ patch and binary | Not present in the uploaded archive | Styled lock needs original system hyprlock or separately rebuilt custom patch |
| `arasaka-logo.png`, dock icon images/SVG, 12 glitch-frame PNGs | Reviewed separately for third-party/brand rights | Visual elements missing or blank in a clean checkout |
| Dashboard `glitch.wav` | Referenced from Quickshell; not in capture | Animation plays silently or fallback fails |
| Wayle wallpaper images | Runtime TOML points to user-local Downloads files | Wallpaper paths need user-supplied assets |
| Kitty shell initialization hook | `arasaka-welcome` script captured, login-shell configuration not | Welcome animation does not auto-run until shell hook configured |
| SDDM/system-wide login theme | Not located in user-owned snapshot | Work-account display manager appearance not restored |
| Zen Browser theme | No final CSS present in submitted source | Browser styling not yet reproducible |
| Vesktop/Vencord QuickCSS | No final CSS present in submitted source | Discord styling not yet reproducible |

## Revision policy

Keep only accepted final code. Do not add the previous v1.2 laggy reactor, earlier Hyprlock dot-fade prototype, or timestamped backups. A repository issue or corrective commit may be made when a working component breaks or when missing final sources are later recovered; there is no routine update schedule.
