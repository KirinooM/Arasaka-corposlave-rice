-- Corposlave Reactor: standalone visualizer in a Hyprland special workspace.
hl.window_rule({
    name = "corposlave-reactor",
    match = { title = "^Corposlave Reactor$" },
    float = true,
    center = true,
    workspace = "special:reactor silent",
    border_size = 0,
    rounding = 0,
})

hl.bind("SUPER + ALT + V", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/corposlave-reactor-toggle"))
