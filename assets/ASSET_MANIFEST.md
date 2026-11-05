# Restored user-supplied visual assets — November 5, 2026

**Status:** These exact PNG/SVG files were supplied from the owner's work-profile configuration as part of the follow-up archival capture. They were reviewed for metadata and obvious inappropriate content. **No original game audio was supplied or committed.** All remain subject to third-party intellectual-property rights and this repository's unofficial-fan-work policy.

| Original relative path (under `~/.config`) | Purpose | Caution |
| --- | --- | --- |
| `hypr/arasaka-lock-logo.png` | Lock screen emblem | Fan rendition of the recognizable Arasaka-style mark; copyright/trademark review required before public redistribution |
| `quickshell/corposlave/arasaka-logo.png` | Dashboard branding | Same image bytes as the lock logo |
| `quickshell/arasaka-splash/arasaka-logo.png` | Splash branding | Same image bytes as the lock logo |
| `quickshell/corposlave/glitch_frames/frame_00.png`–`frame_11.png` | Twelve visual frames for dashboard glitch transition | Fan-made custom interface visuals; check brand text before public release |
| `quickshell/arasaka-dock/icons/{apps,discord,notes,spotify,zen}.png` | Dock icons | Custom minimalist illustrations; naming evokes third-party applications |
| `quickshell/arasaka-dock/icons/{apps,discord,notes,spotify,zen}.svg` | Vector counterparts of dock icons | Custom minimalist illustrations; do not imply app vendor affiliation |

**Deployment:** The images are archived at their original configuration-relative paths beneath `workstation/config/`. On a fresh installation, restore them to the matching `~/.config/` folders alongside the QML files. No automatic extraction or download is necessary, and the source snapshot's QML continues to reference the same names.

**Duplicate handling:** Three logo files have exactly matching SHA-256 content; Git shares their underlying blob and keeps all three paths because the running configs reference those locations independently.

**Rights and privacy:** Repository is private and intended for personal archival. These images are not licensed as official CD PROJEKT RED assets, and no permission to repackage them as commercial branding or to redistribute them publicly is claimed. Before changing visibility to public, revisit the [CD PROJEKT RED fan-content guidelines](https://www.cdprojektred.com/en/fan-content), [User Agreement](https://regulations.cdprojektred.com/en/user_agreement), and relevant icon/vendor terms. If rights cannot be established, leave such visuals out of a public distribution and substitute original generic art.

**Still absent:** `quickshell/corposlave/glitch.wav` (dashboard effect audio), original keyboard game recordings, wallpaper files referenced from Downloads, and system-level login assets. Their absence is intentional pending a separate permissions/provenance review.
