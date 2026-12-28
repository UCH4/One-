import Foundation

/// Algo que hizo un amigo y se ve en el feed: "Sofi armó un partido el jue 21:00 (faltan 2)".
/// La escribe cada uno sobre sí mismo, y solo la pueden leer los amigos que estaban en "para".
struct Actividad: Identifiable, Hashable {
    var id: String
    var autorId: String
    var autorNombre: String
    /// partido, sumo, logro.
    var tipo: String
    var texto: String
    var partidoId: String = ""
    var fecha: Date
    /// Quién reaccionó con qué (los mismos 6 emojis del chat).
    var reacciones: [String: String] = [:]

    /// Se muestra lo de las últimas 2 semanas.
    static let dias: Double = 14.0
    static let tipos: [String] = ["partido", "sumo", "logro"]

    /// Las del feed: de amigos, recientes, sin bloqueados, la más nueva primero.
    static func feed(_ lista: [Actividad], yo: String, bloqueados: Set<String>, ahora: Date = Date()) -> [Actividad] {
        let desde = ahora.addingTimeInterval(-dias * 86400.0)
        return lista.filter { $0.autorId != yo && !bloqueados.contains($0.autorId) && $0.fecha > desde }
            .sorted { $0.fecha > $1.fecha }
    }

    /// "hace 5 min", "hace 3 h", "hace 2 días".
    static func hace(_ fecha: Date, ahora: Date = Date()) -> String {
        let s = max(0.0, ahora.timeIntervalSince(fecha))
        if s < 3600.0 { return "hace \(max(1, Int(s / 60.0))) min" }
        if s < 86400.0 { return "hace \(Int(s / 3600.0)) h" }
        let d = Int(s / 86400.0)
        return d == 1 ? "ayer" : "hace \(d) días"
    }
}
