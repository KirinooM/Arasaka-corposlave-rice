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
