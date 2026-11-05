# Third-party IP and asset distribution policy

## Project identity

Independent, noncommercial, fan-inspired personal desktop configuration. **This is an unofficial fan work and is not approved/endorsed by CD PROJEKT RED.**

Cyberpunk 2077, Arasaka and related marks, visuals, soundtrack, sound effects and game files belong to their respective owners. Open-source dependencies likewise retain their upstream licensing and attribution.

## Why the 22 game keyboard sounds are excluded

The owner uses original Cyberpunk 2077 typing sounds locally. CD PROJEKT RED's [Fan Content Guidelines](https://www.cdprojektred.com/en/fan-content) support various fan creations **subject to restrictions**; they do not give unrestricted permission to redistribute extracted sound files in a standalone workstation project. The [User Agreement](https://regulations.cdprojektred.com/en/user_agreement) expressly includes **sound effects** among protected game content.

**Decision:** archive the loader/toggle/configuration code and the required filename manifest, but **do not commit the original extracted audio files** unless explicit redistribution permission is obtained from the applicable rights holders. A private GitHub repository still involves copying the files to a hosted service, and inviting a collaborator can share them.

Users must supply audio they are legally allowed to use. Compatible options include audio created by the user, audio with a permissive license that covers redistribution and the intended purpose, or audio used under express rights-holder permission. The code may need path edits; renaming files and placing them into the configured directory is the other supported approach.

This same standard applies to game video, boot splash assets, extracted textures, official logos, Spotify art, fonts, third-party CSS themes, and other media. The repository does not grant additional rights to those works. Keep attribution and source license information for anything that can be published.

## Redistribution review

Before adding any asset:

1. Identify its source and copyright owner.
2. Confirm that its license or permission **actually allows repository redistribution** (not merely personal use).
3. Record attribution, original URL and applicable conditions in the relevant component README.
4. Exclude customer/employer content, private work accounts and any files that could expose passwords or operational secrets.
5. If uncertain, commit **only code and asset references**, not the file itself.

GitHub has [copyright-related removal processes](https://docs.github.com/en/site-policy/content-removal-policies/submitting-content-removal-requests) even when content is published unintentionally.

This is a practical project policy, not formal legal advice.
