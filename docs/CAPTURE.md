# Capture the final on-device configuration

The verified source packages cannot, by themselves, reproduce the whole desktop. The authoritative final versions of the remaining configurations live on the laptop.

## Local-only staging

From the `corposlave` account, after cloning this repository:

```bash
bash scripts/capture-workstation.sh
```

The script copies a **small allowlist of known configuration files** to a timestamped directory under `~/Downloads` and saves a basic system-version manifest. It does **not** upload or commit anything. It intentionally skips browser profiles, tokens, passwords, log files, cache directories, SSH, cookies, and miscellaneous backup files.

The script will print the exact output directory.

## Mandatory manual review

Inspect every staged file **before** adding it to Git. At minimum, check for:

- Credentials, API keys, tokens, passwords, account identifiers, work-system URLs, serial numbers or anything proprietary to the employer.
- Local mount points, private paths, personally identifying information, private wallpapers or artwork not licensed for sharing.
- Unexpected symlinks, executable files, scripts that download/execute external code, and machine-specific assumptions.

One possible read-only scan:

```bash
rg -n -i '(password|passwd|secret|token|api.?key|authorization|bearer|client.?secret|private.?key)' ~/Downloads/corposlave-config-review-*
```

This is only a **heuristic**, not a comprehensive secrets scan. If something looks sensitive, do not commit it. Removing a secret from a later commit does **not** erase it from Git history.

## Completing this repository

After review, transfer the approved files to a folder such as `snapshot/2026-11/` in the private repository and document their exact source paths in the README. Only then can this be described as a complete final snapshot. External wallpaper/brand/theme assets should be evaluated for redistribution rights separately.

No automatic import is attempted in this project because preserving an existing, stable desktop and lockscreen matters more than an unreviewed one-click installer.
