-- Workspaces com Alt, como no Mac; o resto com Super.
local M = "SUPER + "
local S = "SUPER + SHIFT + "
local run = hl.dsp.exec_cmd

local ilha = function(p) return run("$HOME/.config/tiling/ilha.sh abre " .. p) end

-- Atalho com descrição: aparece na busca do Super+O (atalhos.py), que também o
-- executa. Sem descrição, use hl.bind direto e ele fica fora da lista.
local acoes = {}
local function atalho(teclas, descricao, acao, opcoes)
    opcoes = opcoes or {}
    opcoes.description = descricao
    acoes[descricao] = acao
    hl.bind(teclas, acao, opcoes)
end
-- Global de propósito: chamada por `hyprctl eval`.
function executa_atalho(descricao)
    local acao = acoes[descricao]
    if type(acao) == "function" then acao() elseif acao then hl.dispatch(acao) end
end

atalho(M .. "Return", "Abrir o terminal", run("ghostty"))
atalho(M .. "D", "Abrir programas", ilha("apps"))
atalho(S .. "Return", "Abrir um projeto: terminal, herdr, Zed ou nvim", ilha("projetos"))
atalho(M .. "Q", "Fechar a janela", hl.dsp.window.close())
atalho(M .. "Escape", "Bloquear a tela", run("$HOME/.config/hypr/bloqueia.sh"))
atalho(S .. "E", "Menu de energia: sair, suspender, desligar", ilha("energia"))
hl.bind(M .. "O", ilha("atalhos")) -- busca nos atalhos
atalho(M .. "A", "Ver todas as janelas abertas", ilha("janelas")) -- todos os apps abertos
atalho(M .. "V", "Histórico de cópias", ilha("copias"))
atalho(M .. "CTRL + V", "Copiar o conteúdo do caminho copiado, ou abrir o link", run("$HOME/.config/tiling/conteudo.sh copia"))
atalho(M .. "N", "Últimos avisos", ilha("avisos"))
atalho(M .. "I", "Agentes do herdr", ilha("agentes"))
atalho(S .. "I", "Ir ao agente que espera por mim", run("$HOME/.config/tiling/agentes.sh proximo"))
-- O mesmo terminal, que vai e volta por cima de tudo, com o que estiver rodando nele.
atalho(M .. "S", "Terminal que vai e volta", function()
    if #hl.get_windows({ class = "com.gregio.flutua" }) > 0 then hl.dispatch(hl.dsp.workspace.toggle_special("terminal"))
    else hl.dispatch(run("ghostty --gtk-single-instance=false --class=com.gregio.flutua --confirm-close-surface=false --working-directory=$HOME/code")) end
end)
atalho(M .. "X", "Encerrar programas e liberar portas", ilha("processos"))
atalho(M .. "M", "Vídeos: buscar e assistir", ilha("videos"))
-- Janela rápida do Zen para validar algo. Com o Zen fechado, abre normalmente no 3:
-- a primeira janela traz as abas da sessão.
local function navegador_rapido(opcao)
    return function()
        if #hl.get_windows({ class = "zen-beta" }) > 0 then
            regra_navegadores:set_enabled(false); regra_rapida:set_enabled(true)
            hl.timer(function() regra_rapida:set_enabled(false); regra_navegadores:set_enabled(true) end, { timeout = 2500, type = "oneshot" })
        end
        hl.dispatch(run("zen-beta " .. opcao))
    end
end
-- Global: a ilha chama por `hyprctl eval` (busca na web, portas).
function abre_site(url) navegador_rapido("--new-window '" .. url:gsub("'", "%%27") .. "'")() end
atalho(M .. "B", "Navegador: janela rápida", navegador_rapido("--blank-window"))
atalho(S .. "B", "Navegador: janela anônima", navegador_rapido("--private-window"))
atalho(M .. "C", "Painel: Wi-Fi, som, brilho, bandeja", ilha("controle"))
atalho(M .. "T", "Trocar o tema", ilha("temas"))
atalho(S .. "T", "Trocar o papel de parede", ilha("papeis"))
atalho(S .. "R", "Religar a ilha", run("$HOME/.config/tiling/ilha.sh"))
atalho(S .. "V", "Apagar o histórico de cópias", run("qs -c ilha ipc call ilha limparCopias || $HOME/.config/tiling/clipboard.sh limpar"))

for _, d in ipairs({ { "H", "left", "esquerda" }, { "J", "down", "baixo" }, { "K", "up", "cima" }, { "L", "right", "direita" } }) do
    atalho(M .. d[1], "Foco na janela: " .. d[3], hl.dsp.focus({ direction = d[2] }))
    atalho(S .. d[1], "Mover a janela: " .. d[3], hl.dsp.window.move({ direction = d[2] }))
end

for i = 1, 10 do
    atalho("ALT + " .. (i % 10), "Ir para o workspace " .. i, hl.dsp.focus({ workspace = i }))
    atalho("ALT + SHIFT + " .. (i % 10), "Enviar a janela para o workspace " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end
atalho("ALT + Tab", "Voltar ao workspace anterior", hl.dsp.focus({ workspace = "previous" }))

atalho(M .. "Z", "Tela cheia", hl.dsp.window.fullscreen())
atalho(M .. "Space", "Janela flutuante ou encaixada", hl.dsp.window.float({ action = "toggle" }))
atalho(M .. "E", "Trocar a divisão: lado a lado ou empilhada", hl.dsp.layout("togglesplit"))
-- Keychron: F3 (janelas) e F4 (grade), com a fileira de cima em modo mídia.
hl.bind("XF86LaunchA", ilha("janelas"))
hl.bind("XF86LaunchB", ilha("copias"))

-- Abas, como o `tabbed` do i3. Super+H/L também passa por elas antes de sair do grupo.
atalho(M .. "W", "Criar ou desfazer grupo em abas", hl.dsp.group.toggle())
atalho(M .. "code:49", "Próxima aba do grupo", hl.dsp.group.next()) -- a tecla do acento grave, acima do Tab
atalho(S .. "code:49", "Aba anterior do grupo", hl.dsp.group.prev())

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
atalho(C .. "H", "Janela na metade esquerda", encaixa(0, 0, 0.5, 1))
atalho(C .. "L", "Janela na metade direita", encaixa(0.5, 0, 0.5, 1))
atalho(C .. "K", "Janela na metade de cima", encaixa(0, 0, 1, 0.5))
atalho(C .. "J", "Janela na metade de baixo", encaixa(0, 0.5, 1, 0.5))
atalho(C .. "5", "Janela no centro, 50%", encaixa(0.25, 0.25, 0.5, 0.5))
atalho(C .. "8", "Janela no centro, 80%", encaixa(0.1, 0.1, 0.8, 0.8))
atalho(C .. "C", "Centralizar a janela", hl.dsp.window.center())

local function redimensiona(x, y)
    return hl.dsp.window.resize({ x = x, y = y, relative = true })
end
atalho(M .. "minus", "Diminuir a largura", redimensiona(-50, 0), { repeating = true })
atalho(M .. "equal", "Aumentar a largura", redimensiona(50, 0), { repeating = true })
atalho(M .. "R", "Modo redimensionar: H J K L, Enter sai", hl.dsp.submap("resize"))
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
atalho(M .. "G", "Tirar ou devolver os espaços entre janelas", function()
    sem_folga = not sem_folga
    hl.config({
        general = { gaps_in = sem_folga and 0 or 6, gaps_out = sem_folga and 0 or 14 },
        decoration = { rounding = sem_folga and 0 or 18 },
    })
end)

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("Print", run("$HOME/.config/tiling/captura.sh"))
atalho(S .. "4", "Print de uma área", run("$HOME/.config/tiling/captura.sh")) -- tecla de captura do Keychron
hl.bind("SHIFT + Print", run("$HOME/.config/tiling/captura.sh tela"))
-- Como no Mac: 3 tela, 4 área, 5 gravar.
atalho(S .. "3", "Print da tela inteira", run("$HOME/.config/tiling/captura.sh tela"))
atalho(S .. "5", "Gravar a tela, ou parar", run("$HOME/.config/tiling/gravar.sh"))
atalho(M .. "P", "Ligar ou desligar o leitor de teclas", run("$HOME/.config/tiling/teclas.sh")) -- liga o leitor de teclas
atalho(S .. "P", "Esconder ou mostrar o quadrinho de teclas", run("$HOME/.config/tiling/teclas.sh alterna")) -- esconde e mostra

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
hl.bind("XF86MonBrightnessUp", run("brightnessctl -q set 5%+; $HOME/.config/tiling/ilha.sh brilho"), sempre)
hl.bind("XF86MonBrightnessDown", run("brightnessctl -q set 5%-; $HOME/.config/tiling/ilha.sh brilho"), sempre)
