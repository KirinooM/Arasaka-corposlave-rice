# Capturing the authoritative final workstation

This project is documented from the **running `corposlave` account**, not reconstructed from a collection of old patches. Repository source must be drawn from that account after confirming its current behavior.

## Step 1 — Discover candidate files

After cloning the private repository, run:

```bash
bash scripts/inventory-workstation.sh
```

The script creates a local file-path inventory under `~/Downloads`. It **does not read, upload, commit, or copy file contents**. Review the list for Wayle/Quickshell, dashboard, CSS, dock, Kitty startup/splash, keyboard FX, Zen/Vesktop/Spicetify, Hyprland/hypridle and other helper scripts. Some configurations may live in system paths that require explicitly authorized read-only export.

## Step 2 — Safely stage a small allowlist

```bash
bash scripts/capture-workstation.sh
```

This copies only specifically allowlisted, regular, non-symlink configuration files into a **local** timestamped review folder under `~/Downloads`; it does not change live config. Unknown paths are **not** bulk copied. Read the `REVIEW_FIRST.txt` file.

## Step 3 — Review privately

Before copying anything into Git, inspect every candidate for passwords, browser tokens, API keys, private paths, confidential work systems, saved sessions, shell history, usernames and private media.

A simple search that may find a few problems (but is not comprehensive):

```bash
rg -n -i '(password|passwd|secret|token|api.?key|authorization|bearer|client.?secret|private.?key)' ~/Downloads/corposlave-config-review-*
```

- **Never** archive Chrome/Zen profiles, cookie stores, extension data, SSH/GPG keys, Wi-Fi credentials, VPN secrets or employer/customer content.
- **Never** commit extracted Cyberpunk 2077 typing samples or other unlicensed game media. Document filename mappings instead.
- Inspect installer scripts for remote downloads, permissions or hardware assumptions.
- Screenshots are optional; redact any visible account, customer, system, or personal details.

## Step 4 — Import approved files

Move *reviewed* files into structured source locations in the clone: `components/` for functional modules, `themes/` for style files, and `assets/` only for redistributable originals. Each new directory should have a README with origin path, dependencies, launch commands, testing and rollback notes.

Do not push an unreviewed dump. A private repository still shares its content with GitHub and any collaborators.

## Step 5 — Audit reproducibility

Record the exact Arch, Hyprland, Hyprlock, Quickshell, Wayle and CAVA versions and selected installed package references. Test on the original machine only when safe, and distinguish successful user checks from untested fresh-install instructions.

No automated full-system deployment is promised.
