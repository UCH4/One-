import Foundation

/// Herramientas de quien administra la app. Solo las ve quien tiene su documento en one_admins
/// (se crea a mano en la consola de Firebase, con el uid como id).
enum Admin {
    /// Señales de que una cuenta puede ser un bot. Vacío si no hay nada raro.
    static func senales(_ p: Perfil) -> [String] {
        var lista: [String] = []
        let nombre = p.nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        if p.zona.trimmingCharacters(in: .whitespaces).isEmpty { lista.append("sin zona") }
        if p.puestos.isEmpty { lista.append("sin puestos") }
        if p.usuario.isEmpty { lista.append("sin @usuario") }
        if nombre.count < 2 { lista.append("nombre vacío") }
        if nombre.contains(where: { "0123456789".contains($0) }) { lista.append("nombre con números") }
        if nombre.count >= 6 && !nombre.contains(" ") && consonantesSeguidas(nombre) >= 5 { lista.append("nombre al azar") }
        if p.punto.latitud == 0.0 && p.punto.longitud == 0.0 { lista.append("sin ubicación") }
        return lista
    }

    /// Desde cuántas señales se marca "sospechosa".
    static let minimoSospecha = 3

    static func sospechosa(_ p: Perfil) -> Bool { senales(p).count >= minimoSospecha }

    /// La racha más larga de consonantes ("xkqzrt" tiene 6).
    static func consonantesSeguidas(_ texto: String) -> Int {
        let consonantes = "bcdfghjklmnñpqrstvwxyz"
        var mejor = 0
        var actual = 0
        for c in texto.lowercased() {
            if consonantes.contains(c) {
                actual += 1
                mejor = max(mejor, actual)
            } else {
                actual = 0
            }
        }
        return mejor
    }
}

/// Una cuenta que quien administra marcó como bot.
struct Sospecha: Identifiable, Hashable {
    var id: String
    var motivo: String
    var fecha: Date
}
