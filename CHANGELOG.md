# Change log

## 2026-11-05 — Recovered accepted component packages and missing-file collector

- Imported the original v1.3 Reactor upgrade/rollback package; verified its shipped QML and CAVA match the captured final workstation files.
- Imported the original v0.3 Hyprlock patch/build/test scripts pinned to upstream v0.9.7. The user-built binary remains excluded.
- Added a local-only two-stage collector for the missing keyboard FX receiver and visual assets, with no compiled sender or original game audio.
- Corrected archive status and installation docs while preserving the prior source snapshot unmodified.


## 2026-11-05 — Final on-device text configuration snapshot

- Reviewed and preserved **33 original text-based files** from the owner's uploaded `corposlave` home configuration.
- Organized the deployed source under `workstation/config/` and `workstation/bin/` while preserving original relative paths and behavior.
- Documented system versions (Arch 7.2.11; Hyprland 0.57.1; Hyprlock 0.9.7), component startup and dependencies.
- Clarified the Quickshell top bar vs. Wayle's hidden bar.
- Audited and documented the keyboard event hook's security limitation: service OFF **does not** disable compositor event emission.
- Excluded the compiled KeyFX sender, missing KeyFX receiver, extracted Cyberpunk audio and image/audio assets pending source/license review.
- Retained StarryNight upstream MIT attribution and added source/restoration guides.
- Added a safety-first dry-run restoration helper; no automatic service enablement or live desktop modification.

## 2026-11-05 — Initial professional archive and catalog

- Established repository layout, security and media-rights policies, AI-assisted authorship disclosure, and change-history expectations.
- Recorded accepted Reactor v1.3 and Hyprlock Scramble v0.3, excluding older failed prototypes.
- Added non-destructive workstation inventory/capture scripts.

**Maintenance:** as-is; updates only for necessary repairs or corrections.
