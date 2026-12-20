pragma Singleton
import QtQuick
import Quickshell
Singleton {
    function icone(id: string): string {
        const e = DesktopEntries.heuristicLookup(id)
        return Quickshell.iconPath(e ? e.icon : id.toLowerCase(), "application-x-executable")
    }
    // Pontua a busca: começo do nome > começo de palavra > trecho > letras em ordem.
    function pontos(alvo: string, busca: string): real {
        const limpa = s => s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
        const a = limpa(alvo), b = limpa(busca)
        if (b === "") return 1
        const i = a.indexOf(b)
        if (i === 0) return 100
        if (i > 0) return a[i - 1] === " " || a[i - 1] === "+" ? 80 : 60
        let p = 0; for (const c of a) if (c === b[p]) p++
        return p === b.length ? 20 - a.length / 20 : 0
    }
}
