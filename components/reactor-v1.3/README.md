# Corposlave Reactor v1.3 — Performance Tuning

Changes from v1.2:

- Removes the large dynamic 2D Canvas and per-frame shadow effects.
- Draws the audio-reactive ring with retained Qt Quick Rectangles.
- Uses Qt Quick Shapes for both branches of the mirrored waveform.
- Keeps album artwork, playback controls, crimson ring, 85% dark glass.
- Uses the active monitor's logical size so UI fits under display scaling.
- Restores 60 CAVA audio updates per second (this is not a verified render FPS measurement).
- Removes ONLY the former exact Hyprland `size = {1450, 840}` rule.

Run as the normal `corposlave` user:

```sh
cd ~/Downloads
unzip -o corposlave-reactor-v1.3.zip
bash ./corposlave-reactor-v1.3/install.sh
```

Then toggle with Super+Alt+V. If something fails, see log:

```sh
tail -50 "${XDG_RUNTIME_DIR}/corposlave-reactor.log"
```

The installer shows a full backup directory. To roll back, supply that exact path to `rollback.sh`.

No root permissions, no package installations, no changes to Wayle.

NOTE: This is a best-effort QML implementation reviewed against Qt/Quickshell documentation, not tested on the target laptop.
