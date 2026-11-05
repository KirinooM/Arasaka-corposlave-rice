# Provenance and AI-assisted development

**Development approach: human-directed design, AI-assisted implementation, human-operated testing.**

The project owner (GitHub: **KirinooM**) established the visual direction, component feature requests, configuration boundaries and acceptance criteria. The owner ran commands, inspected behavior, captured diagnostics, rejected unsuccessful designs and approved working outcomes on the actual Arch Linux `corposlave` workstation.

**OpenAI ChatGPT (GPT-6)** assisted with shell/Python/Lua/QML configuration, technical troubleshooting, iteration, documentation and archive organization. Generated code was not assumed correct or secure merely because a language model produced it.

Key acceptance milestones:

- **Reactor v1.3:** accepted after v1.2 was too large and laggy; on-demand visualizer achieved acceptable size and smoothness.
- **Hyprlock Scramble v0.3:** accepted after an earlier native-dot animation failed to create the intended 700 ms fake-character effect.
- **Wayle/Quickshell bar, dashboard, dock and KeyFX:** integrated into the owner's work profile and captured as installed configuration, with third-party dependencies and excluded media clearly identified.

## Nature of this snapshot

The archive is an **as-installed historical source snapshot** of user-owned configuration files exported on 2026-11-05. Some files are upstream examples or adaptations (not solely model-generated), particularly the stock Hyprland Lua skeleton and Spicetify StarryNight theme. Third-party authorship and applicable licenses must be retained; AI assistance does not transfer third-party ownership.

The first source review located no plainly embedded passwords or access tokens in the included text but was not an independent security audit. Current results reflect owner feedback, not benchmark data or a formal clean-install test.

## Update policy

No scheduled feature updates, ongoing maintenance, platform compatibility promise or support commitment. Changes will be made at the owner's discretion when necessary to fix broken functionality or clarify archival documentation.
