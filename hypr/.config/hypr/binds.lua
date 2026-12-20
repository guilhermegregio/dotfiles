-- Workspaces com Alt, como no Mac; o resto com Super.
local M = "SUPER + "
local S = "SUPER + SHIFT + "
local run = hl.dsp.exec_cmd

hl.bind(M .. "Return", run("ghostty"))
hl.bind(M .. "D", run("fuzzel"))
hl.bind(M .. "Q", hl.dsp.window.close())
hl.bind(M .. "Escape", run("$HOME/.config/hypr/bloqueia.sh"))
hl.bind(S .. "E", run("$HOME/.config/tiling/energia.sh"))
hl.bind(M .. "A", run("$HOME/.config/tiling/janelas.sh")) -- todos os apps abertos
hl.bind(M .. "V", run("$HOME/.config/tiling/clipboard.sh"))
hl.bind(S .. "V", run("$HOME/.config/tiling/clipboard.sh limpar"))

for tecla, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    hl.bind(M .. tecla, hl.dsp.focus({ direction = dir }))
    hl.bind(S .. tecla, hl.dsp.window.move({ direction = dir }))
end

for i = 1, 10 do
    hl.bind("ALT + " .. (i % 10), hl.dsp.focus({ workspace = i }))
    hl.bind("ALT + SHIFT + " .. (i % 10), hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind(M .. "Tab", hl.dsp.focus({ workspace = "previous" }))

hl.bind(M .. "Z", hl.dsp.window.fullscreen())
hl.bind(M .. "Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(M .. "E", hl.dsp.layout("togglesplit"))
-- Keychron: F3 (janelas) e F4 (grade), com a fileira de cima em modo mídia.
hl.bind("XF86LaunchA", run("$HOME/.config/tiling/janelas.sh"))
hl.bind("XF86LaunchB", run("$HOME/.config/tiling/clipboard.sh"))

-- Abas, como o `tabbed` do i3. Super+H/L também passa por elas antes de sair do grupo.
hl.bind(M .. "W", hl.dsp.group.toggle())
hl.bind(M .. "code:49", hl.dsp.group.next()) -- a tecla do acento grave, acima do Tab
hl.bind(S .. "code:49", hl.dsp.group.prev())

-- Posições prontas: a janela vira flutuante e ocupa uma fração da área útil.
-- Super+Space a devolve para o tiling.
local C = "SUPER + CTRL + "
local function encaixa(x, y, w, h)
    return function()
        local jan, mon = hl.get_active_window(), hl.get_active_monitor()
        if not jan or not mon then return end
        local alvo, folga, barra = "address:" .. jan.address, 12, mon.reserved.top
        local larg, alt = mon.width / mon.scale, mon.height / mon.scale - barra
        hl.dispatch(hl.dsp.window.float({ action = "enable", window = alvo }))
        hl.dispatch(hl.dsp.window.resize({
            x = math.floor(larg * w - 2 * folga), y = math.floor(alt * h - 2 * folga),
            relative = false, window = alvo,
        }))
        hl.dispatch(hl.dsp.window.move({
            x = math.floor(mon.x + larg * x + folga), y = math.floor(mon.y + barra + alt * y + folga),
            relative = false, window = alvo,
        }))
    end
end
hl.bind(C .. "H", encaixa(0, 0, 0.5, 1))
hl.bind(C .. "L", encaixa(0.5, 0, 0.5, 1))
hl.bind(C .. "K", encaixa(0, 0, 1, 0.5))
hl.bind(C .. "J", encaixa(0, 0.5, 1, 0.5))
hl.bind(C .. "5", encaixa(0.25, 0.25, 0.5, 0.5))
hl.bind(C .. "8", encaixa(0.1, 0.1, 0.8, 0.8))
hl.bind(C .. "C", hl.dsp.window.center())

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

-- Tira e devolve os espaços entre as janelas, com cantos e borda.
local sem_folga = false
hl.bind(M .. "G", function()
    sem_folga = not sem_folga
    hl.config({
        general = { gaps_in = sem_folga and 0 or 5, gaps_out = sem_folga and 0 or 10, border_size = sem_folga and 1 or 2 },
        decoration = { rounding = sem_folga and 0 or 8 },
    })
end)

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("Print", run("$HOME/.config/tiling/captura.sh"))
hl.bind(S .. "4", run("$HOME/.config/tiling/captura.sh")) -- tecla de captura do Keychron
hl.bind("SHIFT + Print", run("$HOME/.config/tiling/captura.sh tela"))
-- Como no Mac: 3 tela, 4 área, 5 gravar.
hl.bind(S .. "3", run("$HOME/.config/tiling/captura.sh tela"))
hl.bind(S .. "5", run("$HOME/.config/tiling/gravar.sh"))
hl.bind(M .. "P", run("$HOME/.config/tiling/teclas.sh")) -- liga o leitor de teclas
hl.bind(S .. "P", run("$HOME/.config/tiling/teclas.sh alterna")) -- esconde e mostra

local sempre = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", run("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), sempre)
hl.bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), sempre)
hl.bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", run("playerctl previous"), { locked = true })
hl.bind("XF86KbdBrightnessUp", run("$HOME/.config/tiling/luz-teclado.sh mais"), { locked = true })
hl.bind("XF86KbdBrightnessDown", run("$HOME/.config/tiling/luz-teclado.sh menos"), { locked = true })
hl.bind("XF86MonBrightnessUp", run("brightnessctl set 5%+"), sempre)
hl.bind("XF86MonBrightnessDown", run("brightnessctl set 5%-"), sempre)
