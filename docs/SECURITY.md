# Security, privacy and operational cautions

## Private GitHub is not a secret vault

This repository is private to the owner and invited collaborators. GitHub hosts the contents; collaborators may copy them. Do not commit employer data, customer information, browser profiles, authentication tokens, cookies, system keys, recovery codes or full shell histories. Deleting a later commit does not erase leaked data from Git history.

## Keyboard sounds and input monitoring

The keyboard FX feature listens for input events when enabled. Depending on its eventual audited implementation, such an event listener could observe individual keys, key combinations, typing rhythm, or even passwords. **Do not describe the listener as incapable of keylogging until the actual source is audited.**

Minimum privacy expectations: default OFF; visible top-bar on/off control; no hidden startup input logging; no persistence or transmission of key values; avoid broad device permissions; disable before typing passwords, unlocking, handling work credentials or confidential data. Timing itself may expose patterns. See [Keyboard Audio](KEYBOARD_AUDIO.md).

## Custom lockscreen

The custom Hyprlock patch changes rendering while leaving the established authentication mechanism in place. A custom-built locker is **not** inherently security reviewed. Keep the system Hyprlock available and verify a TTY recovery route before experimental changes. Do not forcibly kill a locked session as a shortcut.

## Third-party recordings and content

Original Cyberpunk 2077 sound assets are not uploaded. Private visibility does not imply redistribution permission. See [IP and assets](IP_AND_ASSETS.md).

## Running documentation scripts

Read scripts before execution. Current capture tools are local-only and do not push to GitHub or change the live desktop. Changes to user-owned settings still deserve backups and review. Linux rolling releases may break these configurations; this archive has no ongoing support obligation.
