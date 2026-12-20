//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants { model: Quickshell.screens; Papel { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Cantos { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Fora { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Canto { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Ilha { required property var modelData; screen: modelData } }

    // qs -c ilha ipc call ilha alternar temas (ver tiling/ilha.sh)
    IpcHandler {
        target: "ilha"
        function alternar(modo: string): void { Estado.alternar(modo) }
        function abrirUltimo(): void { const a = Estado.historico[0]; Estado.fechar(); Estado.abreAviso(a) }
        function quantos(): int { return Estado.historico.length }
        function fechar(): void { Estado.fechar() }
        function brilho(): void { Estado.leBrilho(true) }
        function tema(nome: string): void { Tema.aplicar(nome) }
        function limparCopias(): void { Estado.pedeLimpar = true; if (Estado.modo !== "copias") Estado.alternar("copias") }
        function viva(): bool { return Estado.largura > 40 }
    }
}
