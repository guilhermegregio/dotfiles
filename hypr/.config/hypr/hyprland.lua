-- Hyprland (Lua, formato único desde o 0.57). Atalhos em binds.lua.
local tela = { interna = "eDP-1", tv = "HDMI-A-1" }

hl.monitor({ output = tela.interna, mode = "1920x1080@144", position = "0x0", scale = 1 })
hl.monitor({ output = tela.tv, mode = "preferred", position = "1920x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Intel desenha; a NVIDIA entra na lista porque a HDMI sai dela.
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel:/dev/dri/nvidia")
hl.env("PATH", os.getenv("HOME") .. "/.config/tiling/bin:" .. os.getenv("PATH")) -- fuzzel com o tema
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -m fill -i $HOME/gregioos/wallpapers/nix01.png")
    hl.exec_cmd("$HOME/.config/tiling/ilha.sh") -- barra e avisos; waybar e mako são a reserva
    hl.exec_cmd("$HOME/.config/tiling/clipboard.sh iniciar")
    hl.exec_cmd("/run/current-system/sw/libexec/polkit-gnome-authentication-agent-1")
    -- Bloqueia só ao suspender; não há bloqueio por inatividade.
    hl.exec_cmd("swayidle -w before-sleep $HOME/.config/hypr/bloqueia.sh")
end)

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 14,
        border_size = 1,
        col = {
            active_border = { colors = { "rgba(cba6f7ff)", "rgba(89b4faff)" }, angle = 45 },
            inactive_border = "rgba(45475aff)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 18,
        rounding_power = 4, -- canto mais "quadrado", como no macOS
        shadow = { enabled = true, range = 28, render_power = 3, color = "rgba(00000088)", offset = "0 8" },
        -- Só borra quem pede: o Ghostty pede pelo tema da ilha (tiling/tema.sh).
        blur = { enabled = true, size = 8, passes = 3, noise = 0.015, vibrancy = 0.2, brightness = 0.85 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    input = {
        -- Igual ao xkb e ao dconf do gregioos: CapsLock é AltGr.
        kb_layout = "us",
        kb_variant = "intl",
        kb_options = "lv3:caps_switch",
        follow_mouse = 1,
        natural_scroll = true, -- mouse, igual ao GNOME; o touchpad é à parte
        touchpad = { natural_scroll = true },
    },
    binds = { movefocus_cycles_groupfirst = true },
    group = {
        col = { border_active = "rgba(cba6f7ff)", border_inactive = "rgba(45475aff)" },
        groupbar = {
            font_size = 12,
            height = 22,
            gradients = true,
            text_color = "rgba(1e1e2eff)",
            text_color_inactive = "rgba(cdd6f4ff)",
            col = { active = "rgba(cba6f7ff)", inactive = "rgba(313244ff)" },
        },
    },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true, key_press_enables_dpms = true, mouse_move_enables_dpms = true }, -- a tela apagada no bloqueio religa sozinha
})

hl.curve("rapida", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 2.5, bezier = "rapida" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "rapida", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Lugar fixo: 1 terminal, 2 editor, 3 navegadores, 4 notas, 5 APIs.
hl.window_rule({ name = "ghostty", match = { class = "com.mitchellh.ghostty" }, workspace = "1", focus_on_activate = true })
hl.window_rule({ name = "zed", match = { class = "dev.zed.Zed" }, workspace = "2" })
regra_navegadores = hl.window_rule({ name = "navegadores", match = { class = "(zen.*|brave-browser|chromium-browser)" }, workspace = "3" })
hl.window_rule({ name = "obsidian", match = { class = "(obsidian|md.obsidian.Obsidian)" }, workspace = "4" })
hl.window_rule({ name = "insomnia", match = { class = "[iI]nsomnia" }, workspace = "5" })

-- Janela rápida do navegador (Super+B): flutuante, onde eu estiver. Fica desligada
-- e só vale por um instante, no lugar da regra acima (ver binds.lua).
regra_rapida = hl.window_rule({ name = "navegador-rapido", match = { class = "zen.*" }, float = true, center = true, size = "(monitor_w*0.75) (monitor_h*0.8)" })
regra_rapida:set_enabled(false)

-- Programas de terminal abertos pelo launcher (yazi, btop...): janela própria no
-- workspace atual, em vez de irem para o do Ghostty.
hl.window_rule({ name = "tui", match = { class = "com.gregio.tui" }, float = true, center = true, size = "(monitor_w*0.8) (monitor_h*0.8)" })

-- Terminal que vai e volta (Super+S): desce do topo, por cima de qualquer workspace.
hl.window_rule({ name = "flutua", match = { class = "com.gregio.flutua" }, workspace = "special:terminal", float = true, size = "(monitor_w*0.8) (monitor_h*0.6)", move = "(monitor_w*0.1) 54" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2, bezier = "rapida", style = "slidefadevert -50%" })

-- Quadrinho dos atalhos (Super+P): pequeno, sempre visível, sem roubar o foco.
hl.window_rule({ name = "atalhos", match = { class = "com.gregio.teclas" }, float = true, pin = true, no_initial_focus = true, border_size = 0, size = "440 70", move = "((monitor_w-440)/2) (monitor_h-110)" })

require("binds")
