# Archival completeness

**Source snapshot captured:** 2026-11-05. **Original Reactor v1.3 and Hyprlock scramble v0.3 source packages recovered and archived.** **State:** Reviewed code snapshot, not yet a full disaster-recovery image.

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

## Components that still need verification or have deliberate omissions

| Requirement | Why missing | Restore impact |
| --- | --- | --- |
| Original 22 Cyberpunk 2077 typing audio recordings | Protected third-party audio; redistribution rights not verified | Keyboard audio receiver needs separately licensed/local files |
| `~/.local/share/arasaka-keyfx/receiver.py` | Outside original capture allowlist | Keyboard FX service cannot start on a fresh install |
| `~/.local/bin/arasaka-keyfx-send` **source** | Captured file is a compiled ELF; no C/C++ source in upload | Event sender not rebuildable from repository; compiled binary deliberately excluded |
| Custom Hyprlock v0.9.7 C++ patch | **Recovered from original accepted final package and now in `components/hyprlock-scramble-v0.3/`** | Build against matching upstream v0.9.7; never install over system `/usr/bin/hyprlock` |
| Custom Hyprlock user-built binary | Not redistributed; system package still present on the owner machine | Build via pinned source package on the target Arch version |
| `arasaka-logo.png`, dock icon images/SVG, 12 glitch-frame PNGs | Reviewed separately for third-party/brand rights | Visual elements missing or blank in a clean checkout |
| Dashboard `glitch.wav` | Referenced from Quickshell; not in capture | Animation plays silently or fallback fails |
| Wayle wallpaper images | Runtime TOML points to user-local Downloads files | Wallpaper paths need user-supplied assets |
| Kitty shell initialization hook | `arasaka-welcome` script captured, login-shell configuration not | Welcome animation does not auto-run until shell hook configured |
| SDDM/system-wide login theme | Not located in user-owned snapshot | Work-account display manager appearance not restored |
| Zen Browser theme | No final CSS present in submitted source | Browser styling not yet reproducible |
| Vesktop/Vencord QuickCSS | No final CSS present in submitted source | Discord styling not yet reproducible |

## Revision policy

Keep only accepted final code. Do not add the previous v1.2 laggy reactor, earlier Hyprlock dot-fade prototype, or timestamped backups. A repository issue or corrective commit may be made when a working component breaks or when missing final sources are later recovered; there is no routine update schedule.

## Focused next-phase capture

Run `bash scripts/collect-missing-components.sh` on the original work account. It stages the keyboard-FX `receiver.py`, any known sender source if present, and the original UI images in two separate **local-only** review archives. It deliberately excludes game audio, the sender ELF, and shell credential-bearing profile files. Do not commit the visual bundle without a redistribution review.
