# Themes and style files

The actual accepted theme/style files are preserved in their **deployment-relative positions** under `workstation/config/`:

- `workstation/config/wayle/themes/arasaka-crimson.toml` and `styles/index.scss`
- `workstation/config/kitty/arasaka-theme.conf`, `arasaka-layout.conf`, `arasaka-finish.conf`
- `workstation/config/spicetify/Themes/StarryNight-Arasaka/` (MIT upstream-derived)
- UI colors and layouts embedded in each corresponding Quickshell `shell.qml`

Do not invent separate CSS files when the running interface uses QML styling; the Quickshell bar, dashboard, dock, and splash use colors/layouts directly in QML. The submitted Wayle SCSS is a small upstream customization placeholder, not a full authored stylesheet.

Additional Zen Browser and Vesktop QuickCSS from the user's working machine have not yet been collected.
