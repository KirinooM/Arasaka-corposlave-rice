# Security and privacy review

## Archive scope

The uploaded 2026-11-05 snapshot included 34 files, one of which (`arasaka-keyfx-send`) was an **ELF executable**. The repository preserves **33 text-based configuration/script files** and excludes the compiled binary. The source archive was inspected without executing its programs.

A broad text scan did not expose a literal password, personal-access token, bearer header, SSH private key or authentication secret in the included text files. The flags in `hyprlock.conf` and `shell.qml` relate to a password *prompt*, not embedded credentials. **This is a limited source review, not a formal audit or proof of safety.**

## Main security considerations

1. **KeyFX sees keyboard events.** The compositor callback receives key events and publishes key *categories*. The sound-toggle button controls the receiving service, **not** the existence of the callback. This could reveal keystroke timing and classes of input to processes able to read compositor events. No code should claim this is completely safe for secret entry. See [Keyboard Audio](KEYBOARD_AUDIO.md).
2. **Missing KeyFX receiver/source.** `~/.local/share/arasaka-keyfx/receiver.py` was absent; event-sender source was absent. Until these are inspected, the complete keyboard-audio pipeline cannot be security-reviewed.
3. **Custom compiled Hyprlock.** The `arasaka-lock` wrapper invokes a custom user-local Hyprlock binary. Its source patch is absent from this upload. The original system Hyprlock binary is not replaced. Keep a tested recovery path before changing a session locker.
4. **Wi-Fi password handling.** The dashboard uses `Quickshell.Networking` and passes a user-entered PSK to the native `connectWithPsk(...)` API. The visible code clears its input field afterward and does not pass the PSK through a command-line shell. This does not constitute a complete runtime/security audit.
5. **Hardcoded paths.** Some scripts and Wayle runtime settings refer to `/home/corposlave` and specific local media. These are portability issues; review before reusing elsewhere.
6. **Source attribution.** The Spotify theme is adapted from MIT-licensed StarryNight, and the repository includes its license. Proprietary game sound recordings are deliberately excluded.
7. **Work profile separation.** Don't upload browser profiles, employer data, customer repairs, Wi-Fi credentials, passwords, authorization tokens, private keys, or any shell history dump to the repository.

## Private does not mean secret

GitHub private visibility limits who can see the repository, but its contents are still hosted by GitHub and available to invited collaborators. Never use it as a secrets vault. Deleting files in a later commit does not automatically remove them from Git history.

## Runtime and installation safety

No submitted script is automatically executed during source review. `scripts/restore-snapshot.sh` defaults to a dry run and requires explicit `--apply` for modification of user-owned target files; it does not start services or modify another Linux user profile. Anyone applying it should verify the relevant code, package versions and backups.

**No security certification or compatibility warranty is offered.**

## 2026-11-05 follow-up code inspection

The actual KeyFX receiver and sender source have now been recovered under `components/keyboard-fx-v0.3/`. They accept only four category strings over local Unix sockets; the Python receiver filters Hyprland compositor event messages. A focused static review found no outbound internet network client, typed-text log file, or deliberate password extraction in these source files. Their parser passes seven accepted/rejected event tests, and Python/C syntax checks pass.

This **does not** mean the compositor's `input.keyboard.key` callback is inert while the sound service is OFF; its category events remain visible on the local compositor socket. A malicious local process could potentially infer patterns from those events. The safe statement is **"no character logging found in the recovered receiver/sender source"**, not "keyboard input cannot be observed".
