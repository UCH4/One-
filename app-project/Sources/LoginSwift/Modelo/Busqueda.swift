import Foundation

/// Para buscar sin que importen mayúsculas ni tildes: "Martín" se encuentra escribiendo "martin".
enum Busqueda {
    static func normalizar(_ texto: String) -> String {
        var limpio = texto.lowercased()
        let tildes: [String: String] = ["á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u", "ñ": "n"]
        for (con, sin) in tildes { limpio = limpio.replacingOccurrences(of: con, with: sin) }
        return limpio
    }
}
