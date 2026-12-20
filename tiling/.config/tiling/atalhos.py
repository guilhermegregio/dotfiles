#!/usr/bin/env python3
"""Busca nos atalhos da sessão (Super+O): por descrição ou por tecla. Enter executa.

A lista sai da própria config, então nunca fica desatualizada: no Hyprland, da
descrição dos binds; no niri, do hotkey-overlay-title.
"""
import json
import os
import re
import shlex
import subprocess
import time

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
TECLAS = {"Return": "Enter", "Escape": "Esc", "minus": "-", "Minus": "-", "equal": "=", "Equal": "=",
          "code:49": "`", "Space": "Espaço", "BracketLeft": "[", "BracketRight": "]", "Mod": "Super"}


def do_hyprland():
    binds = json.loads(subprocess.check_output(["hyprctl", "binds", "-j"]))
    for b in binds:
        if not b["description"]:
            continue
        tecla = b["key"] or f"code:{b['keycode']}"
        partes = [n for bit, n in MODS if b["modmask"] & bit] + [TECLAS.get(tecla, tecla)]
        desc = b["description"]
        yield "+".join(partes), desc, ["hyprctl", "eval", f"executa_atalho({json.dumps(desc, ensure_ascii=False)})"]


def do_niri():
    config = open(os.path.expanduser("~/.config/niri/config.kdl")).read()
    padrao = r'^\s+(\S+) hotkey-overlay-title="([^"]+)"[^{]*\{ (.+?);? \}'
    for tecla, desc, acao in re.findall(padrao, config, re.M):
        nome, *args = shlex.split(acao.rstrip(";"))
        if nome == "spawn-sh":
            cmd = ["sh", "-c", args[0]]
        elif nome == "spawn":
            cmd = args
        else:
            cmd = ["niri", "msg", "action", nome]
            for a in args:
                m = re.fullmatch(r"([a-z-]+)=(.+)", a)
                cmd += [f"--{m[1]}", m[2]] if m else ["--", a] if a.startswith("-") else [a]
        yield "+".join(TECLAS.get(p, p) for p in tecla.split("+")), desc, cmd


itens = list(do_niri() if os.environ.get("NIRI_SOCKET") else do_hyprland())
linhas = "\n".join(f"{t:<20}{d}" for t, d, _ in itens)
r = subprocess.run(["fuzzel", "--dmenu", "--index", "--prompt", "Atalhos: ", "--width", "72", "--lines", "16"],
                   input=linhas, text=True, capture_output=True)
if r.returncode == 0 and (n := int(r.stdout or -1)) >= 0:
    time.sleep(0.2)  # o foco volta para a janela antes de agir sobre ela
    subprocess.Popen(itens[n][2], start_new_session=True)
