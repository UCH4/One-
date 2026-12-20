import Foundation

/// Localidad de la provincia de Buenos Aires o barrio de Capital. La lista viene de Georef (datos.gob.ar).
struct Localidad: Identifiable, Codable, Hashable {
    let nombre: String
    let partido: String
    let latitud: Double
    let longitud: Double

    var id: String { "\(partido)|\(nombre)" }

    var lugar: Lugar {
        Lugar(nombre: nombre, detalle: partido, zona: nombre, punto: Coordenada(latitud: latitud, longitud: longitud), esZona: true)
    }
}

enum Localidades {
    static let todas: [Localidad] = leer()

    /// Capital primero y después los partidos en orden alfabético.
    static let partidos: [String] = {
        let nombres = Array(Set(todas.map { $0.partido })).sorted { simple($0) < simple($1) }
        return ["Capital Federal"] + nombres.filter { $0 != "Capital Federal" }
    }()

    static func de(_ partido: String) -> [Localidad] {
        todas.filter { $0.partido == partido }.sorted { simple($0.nombre) < simple($1.nombre) }
    }

    /// Las que empiezan con el texto van antes que las que lo tienen en el medio.
    static func buscar(_ texto: String, maximo: Int = 5) -> [Localidad] {
        let pedido = simple(texto)
        guard pedido.count >= 2 else { return [] }
        let coinciden = todas.filter { simple($0.nombre).contains(pedido) }
        let primeras = coinciden.filter { simple($0.nombre).hasPrefix(pedido) }.sorted { $0.nombre.count < $1.nombre.count }
        let otras = coinciden.filter { !simple($0.nombre).hasPrefix(pedido) }
        return Array((primeras + otras).prefix(maximo))
    }

    /// Los mapas suelen devolver el partido ("Almirante Brown"). Lo cambia por la localidad más cercana ("Adrogué").
    static func precisar(_ zona: String, en punto: Coordenada) -> String {
        let generica = ["", "buenos aires", "gran buenos aires", "provincia de buenos aires"].contains(simple(zona))
        let candidatas = generica ? todas : todas.filter { simple($0.partido) == simple(zona) }
        let cercana = candidatas.min { a, b in
            a.lugar.punto.distancia(a: punto) < b.lugar.punto.distancia(a: punto)
        }
        // Hay barrios que se llaman como un partido lejano: "Malvinas Argentinas" está en Almirante Brown y en el norte.
        guard let cercana, cercana.lugar.punto.distancia(a: punto) < 15.0 else { return zona }
        return cercana.nombre
    }

    /// Sin mayúsculas ni acentos, para que "nunez" encuentre "Núñez".
    static func simple(_ texto: String) -> String {
        var limpio = texto.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        for (con, sin) in [("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u"), ("ü", "u"), ("ñ", "n")] {
            limpio = limpio.replacingOccurrences(of: con, with: sin)
        }
        return limpio
    }

    private static func leer() -> [Localidad] {
        guard let archivo = Bundle.module.url(forResource: "localidades", withExtension: "json") else {
            logger.error("Falta localidades.json")
            return []
        }
        do {
            return try JSONDecoder().decode([Localidad].self, from: Data(contentsOf: archivo))
        } catch {
            logger.error("No se pudo leer localidades.json: \(error)")
            return []
        }
    }
}
