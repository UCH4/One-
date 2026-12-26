import Foundation

/// El alias para cobrar alquileres. Vive solo en el teléfono: se manda junto con el pedido de alquiler,
/// que lo ven únicamente el jugador y quien organiza.
enum AliasCobro {
    static var guardado: String {
        get { UserDefaults.standard.string(forKey: "one_alias_cobro") ?? "" }
        set { UserDefaults.standard.set(String(newValue.replacingOccurrences(of: " ", with: "").prefix(60)), forKey: "one_alias_cobro") }
    }
}

/// Lo que se califica de cada compañero al terminar el partido.
enum Aspecto: String, CaseIterable, Identifiable {
    case ataque, defensa, pase, fisico, actitud

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .ataque: return "Ataque"
        case .defensa: return "Defensa"
        case .pase: return "Pase"
        case .fisico: return "Físico"
        case .actitud: return "Actitud"
        }
    }

    var ayuda: String {
        switch self {
        case .ataque: return "Gol, gambeta, llegada"
        case .defensa: return "Marca, quite, cierre"
        case .pase: return "Visión, precisión, juega para el equipo"
        case .fisico: return "Corre, mete, aguanta"
        case .actitud: return "Fair play, respeto, buena onda"
        }
    }
}

/// Lo que un jugador le pone a un compañero en un partido. Las notas van de 1 a 10, de a 0,5:
/// se guardan como medios puntos (de 2 a 20) para que sean números enteros.
struct Calificacion: Hashable {
    var partidoId: String
    var votante: String
    var elegido: String
    /// Aspecto -> medios puntos (2 a 20).
    var medios: [String: Int]
    var etiquetas: [String]
    var fecha: Date

    var id: String { "\(partidoId)_\(votante)_\(elegido)" }

    /// Hasta cuántas horas después del partido se puede calificar.
    static let horas = 48.0
    /// Desde cuántas calificaciones se muestran los promedios: así nadie sabe quién puso qué.
    static let minimoParaMostrar = 3
    /// Las etiquetas que se pueden elegir (hasta 3 por compañero).
    static let etiquetasPosibles: [String] = ["Re buena onda", "Siempre puntual", "Crack", "Buen arquero", "Líder", "Juega para el equipo", "Le pone garra"]
}

/// El promedio de lo que le pusieron sus compañeros a un jugador. Lo calcula el servidor de avisos.
struct Notas: Hashable {
    /// Aspecto -> promedio de 1 a 10.
    var promedios: [String: Double]
    /// Cuántas calificaciones recibió.
    var cantidad: Int
    /// Etiqueta -> cuántas veces se la pusieron.
    var etiquetas: [String: Int]

    var visible: Bool { cantidad >= Calificacion.minimoParaMostrar }

    /// La nota general: el promedio de los cinco aspectos.
    var general: Double {
        let valores = Aspecto.allCases.compactMap { promedios[$0.rawValue] }
        return valores.isEmpty ? 0.0 : valores.reduce(0.0, +) / Double(valores.count)
    }

    /// Las etiquetas más puestas, de mayor a menor (hasta 3).
    var mejoresEtiquetas: [String] {
        let ordenadas = etiquetas.keys.sorted { (etiquetas[$0] ?? 0) == (etiquetas[$1] ?? 0) ? $0 < $1 : (etiquetas[$0] ?? 0) > (etiquetas[$1] ?? 0) }
        return Array(ordenadas.prefix(3))
    }

    /// Para la carta: "NOTA 7,5 · Crack · Líder". Vacío si todavía no tiene 3 calificaciones.
    var textoCarta: String {
        guard visible else { return "" }
        return (["NOTA \(Notas.texto(general))"] + mejoresEtiquetas.prefix(2)).joined(separator: " · ")
    }

    /// 7.5 -> "7,5"; 8.0 -> "8".
    static func texto(_ nota: Double) -> String {
        let medios = Int((nota * 2.0).rounded())
        return medios % 2 == 0 ? "\(medios / 2)" : "\(medios / 2),5"
    }
}
