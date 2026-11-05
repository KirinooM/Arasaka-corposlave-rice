# Keyboard sound system — Arasaka KeyFX v0.3

## Purpose and accepted behavior

A custom input-feedback system for the `corposlave` work profile. A small toggle in the **right island of the top bar** controls whether typing sounds play, with a right-middle OSD indicator. It was configured to **start OFF**, so typing sounds are opt-in per session.

The owner reported the final v0.3 installation as using **22 original Cyberpunk 2077 game keyboard samples** locally:

- **19** alternative letter sounds, randomly selected for normal character typing.
- **1** Enter sound.
- **1** Space sound.
- **1** Backspace sound.

The exact listener, bar hook, sound-player implementation, and final paths are **not yet committed**. Do not treat this description as audited source or assume it cannot access key values.

## Historical setup record — validate before replay

The prior locally distributed package was named `arasaka_keyfx_v03.zip`. The documented commands were:

```bash
bsdtar -xf ~/Downloads/arasaka_keyfx_v03.zip -C ~/Downloads
bash ~/Downloads/arasaka_keyfx_v03/install.sh
python3 ~/Downloads/arasaka_keyfx_v03/enable-hook.py
hyprctl reload
~/.local/bin/arasaka-keyfx on
~/.local/bin/arasaka-keyfx off
```

A `patch-bar.py` helper was also used for the Wayle right-island button. These are **historical commands**, not verified current installation instructions, and the package is **not in the repository**. The final machine files and package contents must be reviewed before they can be published as an installer.

## Sound manifest — metadata only (no bundled game audio)

The source manifest describes these names (all `.m4a`):

```text
TYPING_LETTER_001.m4a ... TYPING_LETTER_019.m4a
TYPING_ENTER_02.m4a
TYPING_SPACE_01.m4a
TYPING_BACKSPACE_01.m4a
```

The 19-letter range above means every zero-padded number from `001` through `019`, inclusive. Some earlier manifests used a different enumeration order; matching the **final installed code's actual paths and names** takes precedence.

**No recordings are shipped.** To use the sound player, supply your own appropriately licensed local sound files and choose either:

1. Rename them to match the final code's filenames and place them in the **exact directory expected by the script**; or
2. Edit the script/configuration's sound path mapping to refer to your actual local files.

The correct installation path will be documented only after the final source files are exported. A name match alone does not grant permission to use or redistribute audio. Do not use extracted game recordings unless you have the rights needed for your use.

## Keyboard input security disclosure

An active key-sound process receives or infers keyboard events. **Depending on its design, that can be equivalent to keystroke monitoring**, even if its intent is only playing a sound. Timing and categories of keys can be sensitive; if the listener has broad input-device access it may also encounter passwords, authentication input and employer information.

Security requirements before making this portable:

- Verify whether the listener uses compositor events, global key hooks, `/dev/input`, or special group privileges. Do not grant extra permissions by default.
- Avoid reading actual typed characters if only key categories are needed; do not record, log, cache, transmit or persist key sequences.
- Keep startup **OFF** by default; provide a prominent toggle and clear OSD state.
- Disable feedback when entering passwords, unlocking sessions, using remote-access/work systems, or typing confidential information. It is safer to assume sensitive input **could** be observed until code inspection proves otherwise.
- Do not present this feature as a secure input privacy guarantee or suggest circumventing host security policies.

The final implementation still requires code inspection; these are design and safety goals, **not verified claims** about the installed software.

## Copyright and trademark

The Cyberpunk 2077 game sounds are third-party protected assets; they are not part of the AI-generated code and are not offered for redistribution. The fan-inspired appearance is unofficial and not endorsed by CD PROJEKT RED. See [rights and asset policy](IP_AND_ASSETS.md).
