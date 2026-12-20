#!/usr/bin/env python3
"""Programas em execução e quem ocupa cada porta, para a ilha (Super+X).

  processos.py lista                      JSON, um item por programa ou container
  processos.py mata <pid> <início> [-9]   encerra o programa e os filhos
  processos.py para <container>           docker stop

Um programa é uma árvore: o navegador com 40 processos é uma linha. A árvore para
em terminal, shell interativo e no compositor, que só hospedam os outros.
"""
import json
import os
import re
import signal
import subprocess
import sys
import time

EU = os.getuid()
CASA = os.path.expanduser("~")
TICK = os.sysconf("SC_CLK_TCK")
SHELLS = {"zsh", "bash", "sh", "fish"}
HOSPEDA = {"systemd", "Hyprland", "niri", "ghostty", "herdr", "uwsm", "start-hyprland"}
# Derrubar estes encerra a sessão ou a própria ilha: não aparecem.
PROTEGE = re.compile(r"^(systemd|\(sd-pam\)|Hyprland|niri|niri-session|uwsm|herdr|quickshell|dbus-.*|pipewire.*|wireplumber|Xwayland|"
                     r"xwayland-satellite|xdg-.*|gvfs.*|dconf-service|at-spi.*|polkit.*|gnome-keyring.*|gcr-.*|ibus.*|swayidle|swaybg|"
                     r"ilha\.sh|wl-paste|wl-copy|clipboard\.sh|waybar|mako|goa-.*|evolution-.*|obexd|fusermount.*|ssh-agent|hyprlock|gdm-.*|start-hyprland|waitpid|signal-handler\.sh|chrome_crashpad_handler)( .*)?$")
INTERPRETA = {"node", "python", "python3", "bun", "deno", "ruby", "java", "beam.smp"}


def le(p, nome):
    try:
        with open(f"/proc/{p}/{nome}", "rb") as f:
            return f.read()
    except OSError:
        return b""


def limpa(s):
    s = os.path.basename(s).lstrip(".")
    return re.sub(r"-wrapped$|-wrapper$", "", s)


class Proc:
    def __init__(self, pid):
        self.pid = pid
        bruto = le(pid, "stat").decode(errors="replace")
        self.comm, resto = bruto[bruto.index("(") + 1:bruto.rindex(")")], bruto[bruto.rindex(")") + 2:].split()
        self.pai, self.ticks, self.inicio = int(resto[1]), int(resto[11]) + int(resto[12]), int(resto[19])
        self.args = [a for a in le(pid, "cmdline").decode(errors="replace").split("\0") if a]
        self.ram = int(le(pid, "statm").split()[1]) - int(le(pid, "statm").split()[2]) if le(pid, "statm") else 0
        self.exe = limpa(self.args[0].split(" ")[0]) if self.args else self.comm

    @property
    def interativo(self):  # shell à espera de comandos, não rodando um script
        return self.exe.lstrip("-") in SHELLS and all(a.startswith("-") and "c" not in a for a in self.args[1:])

    @property
    def nome(self):
        a = self.args
        junto = " ".join(a)
        m = re.search(r"/([\w.-]+)/(?:resources/)?app(?:\.asar)?(?:\s|$)", junto)
        if self.exe == "electron" and m:
            return m[1].removesuffix("-unwrapped")
        base = self.exe.lstrip("-")
        if (base in INTERPRETA or base in SHELLS) and len(a) > 1:
            resto = a[1:]
            if "-m" in resto and resto.index("-m") + 1 < len(resto):  # python -m modulo
                return " ".join(resto[resto.index("-m") + 1:][:2])
            if base in SHELLS and "-c" in resto:
                return " ".join(resto[resto.index("-c") + 1:])[:60] or base
            while resto and resto[0].startswith("-"):
                resto = resto[1:]
            # Só até a primeira opção: depois dela pode vir senha ou token.
            uteis = resto[:next((k for k, x in enumerate(resto) if x.startswith("-")), None)]
            if uteis:
                alvo = limpa(uteis[0])
                if re.fullmatch(r"(index|cli|main|bin|server|start|app)(\.[cm]?js|\.py)?", alvo):  # nome genérico: usa o do pacote
                    m = re.search(r".*/node_modules/((?:@[^/]+/)?[^/]+)/", uteis[0])
                    partes = [x for x in uteis[0].split("/")[:-1] if x not in ("dist", "bin", "src", "lib", "build")]
                    alvo = m[1] if m else partes[-1] if partes else alvo
                return " ".join([re.sub(r"\.(c|m)?js$|\.py$", "", alvo), *uteis[1:3]])[:60]
        return base if base != "exe" else self.comm


def procs():
    r = {}
    for n in os.listdir("/proc"):
        if n.isdigit():
            try:
                # Dentro de container quem responde é o docker, listado à parte.
                if os.stat(f"/proc/{n}").st_uid == EU and b"docker" not in le(n, "cgroup"):
                    r[int(n)] = Proc(int(n))
            except (OSError, ValueError, IndexError):
                pass
    return r


def raiz(p, todos):
    while (pai := todos.get(p.pai)) and not (pai.interativo or pai.exe in HOSPEDA or PROTEGE.match(pai.nome) or PROTEGE.match(pai.exe)):
        p = pai
    return p


def portas():
    r = {}
    for l in subprocess.run(["ss", "-Hltnp"], capture_output=True, text=True).stdout.splitlines():
        c = l.split()
        for pid in re.findall(r"pid=(\d+)", l):
            r.setdefault(int(pid), set()).add(int(c[3].rsplit(":", 1)[1]))
    return r


def janelas():
    try:
        cmd = ["niri", "msg", "-j", "windows"] if os.environ.get("NIRI_SOCKET") else ["hyprctl", "clients", "-j"]
        return {j["pid"]: j.get("class") or j.get("app_id") for j in json.loads(subprocess.run(cmd, capture_output=True, text=True, timeout=2).stdout)}
    except (ValueError, OSError, subprocess.TimeoutExpired):
        return {}


def containers():
    try:
        s = subprocess.run(["docker", "ps", "--format", "{{.Names}}\t{{.Image}}\t{{.Ports}}"], capture_output=True, text=True, timeout=3).stdout
    except (OSError, subprocess.TimeoutExpired):
        return
    for l in s.splitlines():
        nome, imagem, ps = l.split("\t")
        yield {"tipo": "container", "id": nome, "inicio": 0, "nome": nome, "sub": "container · " + imagem.split("/")[-1],
               "portas": sorted({int(x) for x in re.findall(r":(\d+)->", ps)}), "ram": 0, "cpu": 0, "classe": ""}


def lista():
    antes = procs()
    t = time.time()
    portas_, jan, cont = portas(), janelas(), list(containers())
    time.sleep(max(0, 0.35 - (time.time() - t)))
    dt = time.time() - t
    todos, grupos = procs(), {}
    eu = os.getpid()
    for p in todos.values():
        r = raiz(p, todos)
        pai = todos.get(r.pai)
        if eu in (p.pid, r.pid) or p.interativo or PROTEGE.match(r.nome) or PROTEGE.match(r.exe) or (pai and pai.exe == "quickshell" and r.exe in SHELLS):
            continue
        grupos.setdefault(r.pid, []).append(p)
    itens = []
    for pid, g in grupos.items():
        r = todos[pid]
        try:
            onde = os.readlink(f"/proc/{pid}/cwd").replace(CASA, "~", 1)
        except OSError:
            onde = ""
        cpu = sum(p.ticks - antes[p.pid].ticks for p in g if p.pid in antes) / TICK / dt * 100
        itens.append({
            "tipo": "programa", "id": pid, "inicio": r.inicio, "nome": r.nome,
            "sub": " · ".join(x for x in (onde if onde not in ("/", "~") else "", f"pid {pid}", f"{len(g)} processos" if len(g) > 1 else "") if x),
            "portas": sorted({x for p in g for x in portas_.get(p.pid, ())}),
            "ram": round(sum(p.ram for p in g) * 4096 / 1048576), "cpu": round(cpu),
            "classe": next((jan[p.pid] for p in g if p.pid in jan), ""),
        })
    itens.sort(key=lambda i: -i["ram"])
    print(json.dumps(itens + sorted(cont, key=lambda c: c["nome"])))


def mata(pid, inicio, sinal):
    todos = procs()
    alvo = todos.get(pid)
    # O início confere que ainda é o mesmo programa, e não outro que herdou o pid.
    if not alvo or alvo.inicio != inicio or PROTEGE.match(alvo.nome) or PROTEGE.match(alvo.exe):
        return
    arvore = [p.pid for p in todos.values() if raiz(p, todos).pid == pid and p.pid != os.getpid()]
    for p in sorted(arvore, key=lambda x: x != pid):  # o principal primeiro, para ele fechar os filhos
        try:
            os.kill(p, sinal)
        except OSError:
            pass


if sys.argv[1] == "lista":
    lista()
elif sys.argv[1] == "mata":
    mata(int(sys.argv[2]), int(sys.argv[3]), signal.SIGKILL if sys.argv[4:] == ["-9"] else signal.SIGTERM)
elif sys.argv[1] == "para":
    subprocess.run(["docker", "stop", "-t", "5", sys.argv[2]], stdout=subprocess.DEVNULL)
