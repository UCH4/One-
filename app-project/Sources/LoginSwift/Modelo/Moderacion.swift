import Foundation

/// Por qué se reporta a alguien.
enum MotivoReporte: String, CaseIterable, Identifiable, Hashable {
    case insultos, contenido, engano, noVino, otro

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .insultos: return "Insultos, acoso o discriminación"
        case .contenido: return "Contenido inapropiado"
        case .engano: return "Partido falso o intento de estafa"
        case .noVino: return "Se anotó y no fue"
        case .otro: return "Otro"
        }
    }
}

/// Un reporte. Lo lee solo quien administra la app, desde la consola de Firebase.
struct Reporte: Identifiable, Hashable {
    var id: String
    // Quién reporta y a quién.
    var autorId: String
    var reportadoId: String
    var reportadoNombre: String
    var motivo: MotivoReporte
    // Lo que quiera agregar, hasta 300 letras.
    var detalle: String
    // Dónde pasó: "partido:ID", "chat:ID" o "torneo:ID".
    var contexto: String
    var fecha: Date
}

/// Alguien que bloqueé, para la lista de ajustes.
struct Bloqueado: Identifiable, Hashable {
    var id: String
    var nombre: String
}

/// Filtro de palabras ofensivas para los textos que ven los demás.
enum Moderacion {
    /// Palabras enteras que no se aceptan, escritas sin acentos.
    /// Va por palabra completa para no frenar textos como "computadora" o "disputa".
    static let prohibidas: Set<String> = [
        "puto", "puta", "trolo", "trola", "maricon", "marica", "pelotudo", "pelotuda",
        "forro", "forra", "mogolico", "mogolica", "sorete", "conchudo", "conchuda",
        "hdp", "hijodeputa", "chupala", "chupame", "pija", "verga", "garcha",
        "retrasado", "retrasada", "sudaca", "villero", "villera", "nazi", "pajero", "pajera"
    ]

    /// true si el texto tiene alguna palabra prohibida.
    static func ofensivo(_ texto: String) -> Bool {
        // Sin acentos ni mayúsculas, y los números que se usan como letras pasados a letras.
        let simple = Localidades.simple(texto)
            .replacingOccurrences(of: "0", with: "o")
            .replacingOccurrences(of: "1", with: "i")
            .replacingOccurrences(of: "3", with: "e")
            .replacingOccurrences(of: "4", with: "a")
        // Corta en palabras: todo lo que no es letra pasa a ser un espacio.
        let letras = "abcdefghijklmnopqrstuvwxyz"
        var separado = ""
        for letra in simple {
            let una = String(letra)
            separado += letras.contains(una) ? una : " "
        }
        let palabras: [String] = separado.split(separator: " ").map { String($0) }
        for palabra in palabras {
            // También en plural: "putos".
            let singular = palabra.hasSuffix("s") ? String(palabra.dropLast()) : palabra
            if prohibidas.contains(palabra) || prohibidas.contains(singular) { return true }
        }
        // "hijo de puta" separado ya lo frena "puta".
        return false
    }

    /// Aviso que se muestra cuando un texto no pasa el filtro.
    static let aviso = "Ese texto tiene palabras que no se permiten en One."
}
