# Architecture and launch flow

## Components

```text
               System display manager (not archived)
                              |
                        corposlave login
                              |
                     Hyprland 0.57.1
                 ~/.config/hypr/hyprland.lua
                              |
         +--------------------+--------------------+
         |                    |                    |
     Quickshell           Wayle panel         Background daemons
     main profile         (own bar hidden)    hypridle + systemd user
     qs -c corposlave     OSD/wallpaper       Awake/KeyFX
         |
    +----+-----+--------------------+
    |          |                    |
  Top bar   Dashboard          Media/status/OSD
    |          |
    |       Super+Space
    |
    +-- right-island Keyboard FX toggle (sound system service)

On-demand: Super+Alt+V -> ~/.local/bin/corposlave-reactor-toggle
                         -> qs -p ~/.config/quickshell/corposlave-reactor
                         -> special workspace reactor

Login: Hyprland -> qs -c arasaka-dock; qs -c arasaka-splash
Kitty greeting: ~/.local/bin/arasaka-welcome (shell startup hook not captured)
Lock: Super+L or hypridle -> ~/.local/bin/arasaka-lock
                          -> custom user-local Hyprlock executable
Screenshots: Print/F12 -> arasaka-screenshot -> Quickshell choice menu
```

## Confirmed Hyprland startup commands

The `hyprland.start` callback in the captured Lua file launches:

```lua
hl.exec_cmd("qs -c corposlave")
hl.exec_cmd("systemctl --user stop arasaka-awake.service")
hl.exec_cmd("hypridle")
hl.exec_cmd("wayle panel start")
hl.exec_cmd("qs -c arasaka-dock")
hl.exec_cmd("sh -c 'sleep 1; exec qs -c arasaka-splash'")
```

This explains why the Quickshell bar and dashboard load when the user signs in. The Wayle bar's own configuration has `show = false`, so the visible island bar is **Quickshell**, despite the Wayle process also running for its other desktop integration.

## Keyboard and UI shortcuts

| Shortcut | Role |
| --- | --- |
| `Super+Space` | Quickshell dashboard IPC toggle (`arasaka toggle`) |
| `Super+Alt+V` | Open/close the standalone Reactor v1.3 overlay |
| `Super+L` | User-local Arasaka Hyprlock wrapper |
| `Print`, `F12` | Screenshot selection and Save/Discard Quickshell menu |

Additional default and user bindings are preserved in the original `hyprland.lua`.

## Awake vs automatic locking

`hypridle.conf` specifies a 300-second timer with `arasaka-can-lock` as a condition. The `arasaka-awake.service` uses `systemd-inhibit` to inhibit automatic idle when the workbench Awake control is turned on. Manual `Super+L` must still lock independently. Systemd and session-lock semantics may change after software updates.

## Keyboard audio control and security nuance

Hyprland's Lua hook `hl.on("input.keyboard.key", ...)` categorizes key-down events as `letter`, `space`, `enter`, or `backspace`. It emits a custom `arasaka-keyfx` event through the compositor event interface. The bar's button starts/stops a `systemd --user` Python receiver service via `~/.local/bin/arasaka-keyfx`.

**Important:** stopping the *receiver service* does not remove the Lua keyboard callback; category events can still be emitted when the sounds are off. This is not a secure keystroke privacy guarantee. The original receiver and optional sender C source are now captured; see [keyboard audio](KEYBOARD_AUDIO.md).

## Missing media

The QML modules now have their original **custom logos/icons and twelve glitch-frame images** preserved at the expected paths in `workstation/config/`. Their inclusion is subject to the fan-work trademark/copyright notices in [asset manifest](../assets/ASSET_MANIFEST.md). The local `glitch.wav` and external wallpapers remain absent, so related audio/background effects may still be missing in a clean reconstruction.
