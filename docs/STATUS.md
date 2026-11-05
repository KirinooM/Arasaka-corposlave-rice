# Archive status — November 5, 2026

**State:** Comprehensive, reviewed **user configuration snapshot**, including restored visual files and the complete locally recovered KeyFX receiver/sender source. **Not a full, independently verified clean-install or disaster-recovery image.**

## Source and visuals now in Git

- Arch Linux/Hyprland Lua configuration, idle/lock settings, user-level helpers and systemd units.
- Main Quickshell top bar and dashboard, dock, splash and screenshot QML.
- Reactor Core **v1.3** accepted QML/CAVA plus archived original installer and rollback scripts.
- Hyprlock Scramble **v0.3** original patch and pinned-build script targeting upstream Hyprlock **v0.9.7** (prebuilt system/auth executable excluded).
- Kitty theme/layout and welcome animation code; Wayle configuration/SCSS/theme and StarryNight-Arasaka Spicetify source (with upstream attribution).
- Keyboard FX **v0.3** actual `receiver.py` and `sender.c`, corresponding toggle wrapper, **historical** install/migration scripts, syntax/category tests, and current Hyprland/QML integration. Original ELF is not needed for rebuilding the optional sender.
- User-provided visual assets: **3 identical-position Arasaka-style logo images**, **12 custom glitch animation frames**, **5 custom dock icons** in both PNG and SVG formats. These are preserved in the **private** fan-work archive at their original config-relative paths. They have third-party intellectual-property caveats and must be reviewed again before public sharing.

## Remaining limitations and missing local inputs

| Item | Reason and effect |
| --- | --- |
| Original 22 game/Opera GX keyboard recordings | Intentionally omitted: third-party copyrighted audio; use 22 **licensed WAV samples** with the expected names, 48 kHz mono 16-bit PCM |
| Dashboard `glitch.wav` sound | Not in source/visual captures; transition displays but sound will not play without a lawfully supplied clip |
| Wayle wallpaper images from the owner's Downloads | Not yet captured; exact wallpapers are not reproducible until rights-reviewed local images are supplied |
| User-built Hyprlock executable | Excluded intentionally; patch and build script are included, must be compiled against matching upstream source and tested locally |
| Kitty interactive shell startup hook | Greeting source is archived, but dotfile hook not yet inspected/exported; manual shell config needed |
| SDDM/system-level login and boot theme | Not in work user's capture; needs separate, carefully authorized read-only inspection |
| Zen Browser theme and Vesktop/Vencord QuickCSS | Not in finalized workstation snapshot; an older QuickCSS file exists separately and must not be published as final without comparison |
| Exact package dependency versions and clean reinstall | Host manifest is present; complete cross-version verification and a fresh test machine are not available |

## Security and intellectual-property cautions

The KeyFX compositor callback continues emitting **keypress categories and timings** even when the bar toggle is OFF. The recovered receiver and sender do not intentionally expose typed text or access outbound networks, based on source inspection. This is **not** a comprehensive security audit; do not enable the feature while handling sensitive input unless the event-hook implications are understood.

This is a **private, noncommercial fan-inspired documentation archive**. Some visual files show Arasaka-inspired marks and application identifiers. The developer claims neither CD PROJEKT RED endorsement nor unrestricted public redistribution rights. The original game sound files are **not** present.

## Release and maintenance

No release cadence or guarantee of external compatibility. Only record necessary repairs and updates to the archival accuracy. Known superseded prototypes are excluded.

## Screenshot documentation

Eight owner-provided screenshots of the accepted workstation were added as optimized full-dimension WebP images under [`docs/screenshots/`](screenshots/). The [annotated gallery](GALLERY.md) links each screenshot to the archived source files implementing the depicted UI, script, or shell behavior. The dashboard's displayed Wi-Fi and Bluetooth identifiers were redacted in the documentation image. Screenshots are **documentation**, not a clean-install test or separate media redistribution license.
