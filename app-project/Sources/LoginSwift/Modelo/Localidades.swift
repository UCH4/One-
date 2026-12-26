import Foundation

/// Localidad de cualquier provincia (o barrio de la Ciudad). La lista viene de Georef (datos.gob.ar).
struct Localidad: Identifiable, Codable, Hashable {
    let nombre: String
    /// Partido o departamento.
    let partido: String
    let latitud: Double
    let longitud: Double
    let provincia: String

    // Hay localidades con el mismo nombre en distintos partidos y provincias, por eso el id lleva los tres.
    var id: String { "\(provincia)|\(partido)|\(nombre)" }

    /// "Adrogué · Almirante Brown", o con la provincia si no es Buenos Aires: "Nueva Córdoba · Capital, Córdoba".
    var detalle: String {
        Localidades.esPorteña(provincia) || provincia == partido ? partido : "\(partido), \(provincia)"
    }

    // La convierte en un Lugar, que es lo que usan el mapa y los buscadores.
    var lugar: Lugar {
        Lugar(nombre: nombre, detalle: detalle, zona: nombre, punto: Coordenada(latitud: latitud, longitud: longitud), esZona: true)
    }
}

// Lista de localidades y sus búsquedas.
enum Localidades {
    // Se lee del archivo una sola vez, la primera que se usa.
    static let todas: [Localidad] = leer()
    /// El nombre de cada una sin acentos ni mayúsculas, calculado una vez (buscar es mucho más rápido).
    static let claves: [String] = todas.map { simple($0.nombre) }

    static func esPorteña(_ provincia: String) -> Bool { provincia == "Buenos Aires" || provincia == "Ciudad de Buenos Aires" }

    /// La Ciudad y Buenos Aires primero (donde está la mayoría), después el resto en orden alfabético.
    static let provincias: [String] = {
        let nombres = Array(Set(todas.map { $0.provincia })).sorted { simple($0) < simple($1) }
        let primeras = ["Ciudad de Buenos Aires", "Buenos Aires"]
        return primeras.filter { nombres.contains($0) } + nombres.filter { !primeras.contains($0) }
    }()

    static func provincias(con texto: String) -> [String] {
        let pedido = simple(texto)
        if pedido.isEmpty { return provincias }
        return provincias.filter { simple($0).contains(pedido) }
    }

    /// Partidos (o departamentos) de una provincia que contienen el texto. Sin texto, todos.
    static func partidos(de provincia: String, con texto: String = "") -> [String] {
        let pedido = simple(texto)
        let nombres = Array(Set(todas.filter { $0.provincia == provincia }.map { $0.partido })).sorted { simple($0) < simple($1) }
        if pedido.isEmpty { return nombres }
        return nombres.filter { simple($0).contains(pedido) }
    }

    // Localidades de un partido, ordenadas. Con texto, solo las que coinciden.
    static func de(_ partido: String, en provincia: String, con texto: String = "") -> [Localidad] {
        let pedido = simple(texto)
        return todas
            .filter { $0.provincia == provincia && $0.partido == partido && (pedido.isEmpty || simple($0.nombre).contains(pedido)) }
            .sorted { simple($0.nombre) < simple($1.nombre) }
    }

    /// Las que empiezan con el texto van antes que las que lo tienen en el medio.
    static func buscar(_ texto: String, maximo: Int = 5) -> [Localidad] {
        // Texto buscado, sin acentos ni mayúsculas.
        let pedido = simple(texto)
        // Con una sola letra habría demasiados resultados.
        guard pedido.count >= 2 else { return [] }
        // filter se queda con las que contienen el texto.
        var primeras: [Localidad] = []
        var otras: [Localidad] = []
        for i in 0..<todas.count where claves[i].contains(pedido) {
            if claves[i].hasPrefix(pedido) { primeras.append(todas[i]) } else { otras.append(todas[i]) }
        }
        // Las que empiezan con el texto, las más cortas primero.
        primeras.sort { $0.nombre.count < $1.nombre.count }
        // prefix corta la lista en el máximo pedido.
        return Array((primeras + otras).prefix(maximo))
    }

    /// Los mapas suelen devolver el partido ("Almirante Brown"). Lo cambia por la localidad más cercana ("Adrogué").
    static func precisar(_ zona: String, en punto: Coordenada) -> String {
        // Nombres tan generales que no dicen nada.
        let generica = ["", "buenos aires", "gran buenos aires", "provincia de buenos aires"].contains(simple(zona)) || provincias.contains(where: { simple($0) == simple(zona) })
        // Si es general busca en toda la provincia, y si no, solo en ese partido.
        let candidatas = generica ? todas : todas.filter { simple($0.partido) == simple(zona) }
        // min encuentra la de menor distancia al punto.
        let cercana = candidatas.min { a, b in
            a.lugar.punto.distancia(a: punto) < b.lugar.punto.distancia(a: punto)
        }
        // Hay barrios que se llaman como un partido lejano: "Malvinas Argentinas" está en Almirante Brown y en el norte.
        guard let cercana, cercana.lugar.punto.distancia(a: punto) < 15.0 else { return zona }
        return cercana.nombre
    }

    /// Sin mayúsculas ni acentos, para que "nunez" encuentre "Núñez".
    static func simple(_ texto: String) -> String {
        // Minúsculas y sin espacios en las puntas.
        var limpio = texto.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        // Recorre los pares: letra con acento y letra sin acento.
        for (con, sin) in [("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u"), ("ü", "u"), ("ñ", "n")] {
            limpio = limpio.replacingOccurrences(of: con, with: sin)
        }
        return limpio
    }

    // Lee el archivo que viene adentro de la app.
    private static func leer() -> [Localidad] {
        // Bundle.module son los archivos incluidos en la app.
        guard let archivo = Bundle.module.url(forResource: "localidades", withExtension: "json") else {
            logger.error("Falta localidades.json")
            // Sin el archivo devuelve una lista vacía, así la app no se cierra.
            return []
        }
        do {
            // Convierte el JSON en una lista de Localidad.
            return try JSONDecoder().decode([Localidad].self, from: Data(contentsOf: archivo))
        } catch {
            logger.error("No se pudo leer localidades.json: \(error)")
            return []
        }
    }
}
