//@ pragma IconTheme Adwaita
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants { model: Quickshell.screens; Papel { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Cantos { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Fora { required property var modelData; screen: modelData } }
    Variants { model: Quickshell.screens; Ilha { required property var modelData; screen: modelData } }

    // qs -p <pasta> ipc call ilha alternar temas
    IpcHandler {
        target: "ilha"
        function alternar(modo: string): void { Estado.alternar(modo) }
        function abrirUltimo(): void { const a = Estado.historico[0]; Estado.fechar(); Estado.abreAviso(a) }
        function quantos(): int { return Estado.historico.length }
        function fechar(): void { Estado.fechar() }
        function brilho(): void { Estado.leBrilho(true) }
        function mostrar(passageiro: string): void { Estado.mostrar(passageiro, 2500) }
        function tema(nome: string): void { Tema.aplicar(nome) }
        function papel(caminho: string): void { Tema.papel = caminho }
        function rato(sim: bool): void { Estado.mouse = sim }
    }
}
