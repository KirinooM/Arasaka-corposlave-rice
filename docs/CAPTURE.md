# Source capture workflow

The initial source audit and capture were performed on the user's `corposlave` Arch session on 2026-11-05. A conservative, user-local snapshot was provided as `corposlave-source-review.tar.gz`. This archive contained 34 files, including a compiled KeyFX helper. The current Git repository preserves the **33 source-text files** under `workstation/` and excludes the binary.

## How the inventory was made

```bash
bash scripts/inventory-workstation.sh
bash scripts/capture-workstation.sh
```

Those scripts are **non-destructive and local-only**. The inventory lists candidate paths and the capture script copies an explicit allowlist to `~/Downloads/corposlave-config-review-YYYYMMDD-HHMMSS/`. No automatic upload, live configuration overwrite or service restart occurs.

## Content review

The source was inspected without executing its scripts. A basic secret-pattern scan, source inspection, dependency mapping and manual review found no obvious embedded passwords or access tokens in the included text files. This is **not** a guarantee or formal security audit. The collector did not include browser profiles, credentials, cookies, SSH keys, work/customer records or copyrighted Cyberpunk recordings.

Original proprietary or potentially restricted logo, icon, glitch-frame and wallpaper files were set aside for separate rights review. `arasaka-keyfx-send` was found to be a compiled ELF; it is excluded until corresponding human-readable source/build instructions are recovered.

## Future updates

Run the inventory on the original machine after a necessary fix. Compare actual current files with the archived originals, review for new credentials or licensing issues, then update only accepted finalized files. Keep a short changelog entry. Do not add timestamped backups, failed prototypes or archived game audio.

## Restore versus capture

`capture-workstation.sh` is for **export/review only**. `restore-snapshot.sh` is for **deployment**, defaults to a dry run, and requires `--apply`. Review it carefully before running, since the repository captures one particular user's paths and package versions.

## Final missing-code / visual review stage

The original v0.3 Hyprlock patch package and v1.3 Reactor installer have since been recovered into `components/`. The remaining known dependencies are the keyboard-FX `receiver.py`, the original sender source (if present), the Kitty welcome shell hook, system SDDM assets, Zen/Vesktop styling, and visuals referenced by QML.

On the **original** work account, with the GitHub clone updated, run:

```bash
cd ~/Downloads/Arasaka-corposlave-rice
git pull --ff-only
bash scripts/collect-missing-components.sh
```

The collector writes a **code review archive** for known text sources and a **separate visual review archive** for candidate images. Both stay in `~/Downloads`; nothing is automatically shared, committed, or installed. It will not copy original Cyberpunk sound recordings, the compiled key sender, shell startup profiles, or browser data. Review results, especially `receiver.py` and image provenance, before uploading either archive for examination.

The possible `arasaka-welcome` shell hook is reported only as a local inspection command; shell profiles are not collected due to possible secrets.
