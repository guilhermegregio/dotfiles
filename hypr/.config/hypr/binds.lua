-- Atalhos do AeroSpace, com Super no lugar do Alt: Alt+1..9 é do herdr.
local M = "SUPER + "
local S = "SUPER + SHIFT + "
local run = hl.dsp.exec_cmd

hl.bind(M .. "Return", run("ghostty"))
hl.bind(M .. "D", run("fuzzel"))
hl.bind(M .. "Q", hl.dsp.window.close())
hl.bind(M .. "Escape", run("$HOME/.config/hypr/bloqueia.sh"))
hl.bind(S .. "E", hl.dsp.exit())

for tecla, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    hl.bind(M .. tecla, hl.dsp.focus({ direction = dir }))
    hl.bind(S .. tecla, hl.dsp.window.move({ direction = dir }))
end

for i = 1, 10 do
    hl.bind(M .. (i % 10), hl.dsp.focus({ workspace = i }))
    hl.bind(S .. (i % 10), hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(M .. "Tab", hl.dsp.focus({ workspace = "previous" }))

hl.bind(M .. "Z", hl.dsp.window.fullscreen())
hl.bind(M .. "Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(M .. "E", hl.dsp.layout("togglesplit"))
hl.bind(M .. "W", hl.dsp.group.toggle()) -- abas, como o `tabbed` do i3

local function redimensiona(x, y)
    return hl.dsp.window.resize({ x = x, y = y, relative = true })
end
hl.bind(M .. "minus", redimensiona(-50, 0), { repeating = true })
hl.bind(M .. "equal", redimensiona(50, 0), { repeating = true })
hl.bind(M .. "R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("H", redimensiona(-50, 0), { repeating = true })
    hl.bind("J", redimensiona(0, 50), { repeating = true })
    hl.bind("K", redimensiona(0, -50), { repeating = true })
    hl.bind("L", redimensiona(50, 0), { repeating = true })
    hl.bind("Return", hl.dsp.submap("reset"))
    hl.bind("Escape", hl.dsp.submap("reset"))
end)

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("Print", run([[grim -g "$(slurp)" - | wl-copy]]))
hl.bind("SHIFT + Print", run("grim - | wl-copy"))

local sempre = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), sempre)
hl.bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), sempre)
hl.bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", run("playerctl previous"), { locked = true })
hl.bind("XF86MonBrightnessUp", run("brightnessctl set 5%+"), sempre)
hl.bind("XF86MonBrightnessDown", run("brightnessctl set 5%-"), sempre)
