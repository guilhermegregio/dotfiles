-- Hyprland (Lua, formato único desde o 0.57). Atalhos em binds.lua.
local tela = { interna = "eDP-1", tv = "HDMI-A-1" }

hl.monitor({ output = tela.interna, mode = "1920x1080@144", position = "0x0", scale = 1 })
hl.monitor({ output = tela.tv, mode = "preferred", position = "1920x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Intel desenha; a NVIDIA entra na lista porque a HDMI sai dela.
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel:/dev/dri/nvidia")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -m fill -i $HOME/gregioos/wallpapers/nix01.png")
    hl.exec_cmd("waybar -c $HOME/.config/waybar/hyprland.jsonc")
    hl.exec_cmd("mako")
    hl.exec_cmd("/run/current-system/sw/libexec/polkit-gnome-authentication-agent-1")
    -- Bloqueia só ao suspender; não há bloqueio por inatividade.
    hl.exec_cmd("swayidle -w before-sleep $HOME/.config/hypr/bloqueia.sh")
end)

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(cba6f7ff)", "rgba(89b4faff)" }, angle = 45 },
            inactive_border = "rgba(45475aff)",
        },
        layout = "dwindle",
    },
    decoration = {
        rounding = 8,
        shadow = { enabled = false },
        blur = { enabled = false }, -- poupa a GPU; opacidade já vem do Ghostty
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    input = {
        -- Igual ao xkb e ao dconf do gregioos: CapsLock é AltGr.
        kb_layout = "us",
        kb_variant = "intl",
        kb_options = "lv3:caps_switch",
        follow_mouse = 1,
        touchpad = { natural_scroll = true },
    },
    misc = { force_default_wallpaper = 0, disable_hyprland_logo = true },
})

hl.curve("rapida", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 2.5, bezier = "rapida" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "rapida", style = "slide" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Mesmos lugares do AeroSpace.
hl.window_rule({ name = "ghostty", match = { class = "com.mitchellh.ghostty" }, workspace = "1" })
hl.window_rule({ name = "zed", match = { class = "dev.zed.Zed" }, workspace = "2" })
hl.window_rule({ name = "zen", match = { class = "zen.*" }, workspace = "5" })

require("binds")
