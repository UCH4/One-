import Foundation

/// Parte de la cancha. Sirve para filtrar sin importar el formato.
enum Linea: String, CaseIterable, Identifiable, Hashable {
    case arco = "Arquero"
    case defensa = "Defensa"
    case medio = "Mediocampo"
    case ataque = "Ataque"

    var id: String { rawValue }
}

/// Todos los puestos. Cada formato usa los suyos: ver `Formato.posiciones`.
enum Posicion: String, CaseIterable, Codable, Identifiable, Hashable {
    case arquero
    case cierre, defensor, central, lateral, lateralDerecho, lateralIzquierdo
    case ala, mediocampista, volante, volanteCentral, volanteDerecho, volanteIzquierdo, enganche
    case pivot, delantero, extremoDerecho, extremoIzquierdo

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .arquero: return "Arquero"
        case .cierre: return "Cierre"
        case .defensor: return "Defensor"
        case .central: return "Defensor central"
        case .lateral: return "Lateral"
        case .lateralDerecho: return "Lateral derecho"
        case .lateralIzquierdo: return "Lateral izquierdo"
        case .ala: return "Ala"
        case .mediocampista: return "Mediocampista"
        case .volante: return "Volante por afuera"
        case .volanteCentral: return "Volante central"
        case .volanteDerecho: return "Volante derecho"
        case .volanteIzquierdo: return "Volante izquierdo"
        case .enganche: return "Enganche"
        case .pivot: return "Pivot"
        case .delantero: return "Delantero"
        case .extremoDerecho: return "Extremo derecho"
        case .extremoIzquierdo: return "Extremo izquierdo"
        }
    }

    /// Para los botones de la cancha, donde no entra el nombre completo.
    var corto: String {
        switch self {
        case .central: return "Central"
        case .lateralDerecho: return "Lat. der."
        case .lateralIzquierdo: return "Lat. izq."
        case .mediocampista: return "Medio"
        case .volante: return "Volante"
        case .volanteCentral: return "Vol. central"
        case .volanteDerecho: return "Vol. der."
        case .volanteIzquierdo: return "Vol. izq."
        case .extremoDerecho: return "Ext. der."
        case .extremoIzquierdo: return "Ext. izq."
        default: return nombre
        }
    }

    var linea: Linea {
        switch self {
        case .arquero: return .arco
        case .cierre, .defensor, .central, .lateral, .lateralDerecho, .lateralIzquierdo: return .defensa
        case .ala, .mediocampista, .volante, .volanteCentral, .volanteDerecho, .volanteIzquierdo, .enganche: return .medio
        case .pivot, .delantero, .extremoDerecho, .extremoIzquierdo: return .ataque
        }
    }
}

enum Formato: Int, CaseIterable, Codable, Identifiable, Hashable {
    case cinco = 5
    case siete = 7
    case once = 11

    var id: Int { rawValue }
    var nombre: String { "Fútbol \(rawValue)" }
    var jugadores: Int { rawValue * 2 }

    /// El primero de cada línea es el más común: se usa para pasar los perfiles viejos.
    var posiciones: [Posicion] {
        switch self {
        case .cinco: return [.arquero, .cierre, .ala, .pivot]
        case .siete: return [.arquero, .central, .lateral, .mediocampista, .volante, .delantero]
        case .once: return [.arquero, .central, .lateralDerecho, .lateralIzquierdo, .volanteCentral, .volanteDerecho, .volanteIzquierdo, .enganche, .delantero, .extremoDerecho, .extremoIzquierdo]
        }
    }
}

struct Coordenada: Codable, Hashable {
    var latitud: Double
    var longitud: Double

    /// Punto de partida hasta que la persona elige su zona: el Obelisco.
    static let inicial = Coordenada(latitud: -34.6037, longitud: -58.3816)

    /// Corrida hasta medio kilómetro: los demás ven tu perfil, no tu casa.
    var aproximada: Coordenada {
        Coordenada(latitud: (latitud * 100.0).rounded() / 100.0, longitud: (longitud * 100.0).rounded() / 100.0)
    }

    /// Distancia en kilómetros (haversine).
    func distancia(a otra: Coordenada) -> Double {
        let rad = Double.pi / 180.0
        let dLat = (otra.latitud - latitud) * rad
        let dLon = (otra.longitud - longitud) * rad
        let senoLat = sin(dLat / 2.0)
        let senoLon = sin(dLon / 2.0)
        let h = senoLat * senoLat + cos(latitud * rad) * cos(otra.latitud * rad) * senoLon * senoLon
        return 2.0 * 6371.0 * asin(min(1.0, sqrt(h)))
    }
}

/// Lugares que el organizador busca cubrir en una posición.
struct Cupo: Codable, Hashable {
    var posicion: Posicion
    var cantidad: Int
}

struct Partido: Identifiable, Codable, Hashable {
    var id: String
    var formato: Formato
    var direccion: String
    var zona: String
    var lugar: Coordenada
    var fecha: Date
    var organizadorId: String
    var organizadorNombre: String
    var cupos: [Cupo]
    /// Quién juega y de qué: id del jugador -> posición.
    var aceptados: [String: String] = [:]
    var cancelado: Bool = false

    var resumen: String { zona.isEmpty ? formato.nombre : "\(formato.nombre) en \(zona)" }
}

enum EstadoSolicitud: String, Codable, Hashable {
    case pendiente, aceptada, rechazada
}

struct Solicitud: Identifiable, Codable, Hashable {
    var id: String
    var partidoId: String
    var organizadorId: String
    var jugadorId: String
    var jugadorNombre: String
    var posicion: Posicion
    var estado: EstadoSolicitud
}

struct Mensaje: Identifiable, Codable, Hashable {
    var id: String
    var partidoId: String
    var autorId: String
    var autorNombre: String
    var texto: String
    var fecha: Date
}

/// App que abre "Cómo llegar".
enum AppMapas: String, CaseIterable, Codable, Identifiable, Hashable {
    case sistema, google, waze

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .sistema:
            #if SKIP
            return "La del teléfono"
            #else
            return "Apple Maps"
            #endif
        case .google: return "Google Maps"
        case .waze: return "Waze"
        }
    }

    func enlace(a destino: Coordenada) -> URL? {
        let punto = "\(destino.latitud),\(destino.longitud)"
        switch self {
        case .sistema:
            #if SKIP
            return URL(string: "geo:\(punto)?q=\(punto)")
            #else
            return URL(string: "https://maps.apple.com/?daddr=\(punto)")
            #endif
        case .google:
            return URL(string: "https://www.google.com/maps/dir/?api=1&destination=\(punto)")
        case .waze:
            return URL(string: "https://waze.com/ul?ll=\(punto)&navigate=yes")
        }
    }
}

struct Perfil: Codable, Hashable {
    var id: String
    var nombre: String
    /// De qué juega en cada formato: "5" -> "arquero". Si un formato no está, no lo juega.
    var puestos: [String: String]
    var zona: String
    var punto: Coordenada
    var radioKm: Int
    var appMapas: AppMapas
    var presentacion: String = ""

    func puesto(_ formato: Formato) -> Posicion? { Puestos.leer(puestos, formato) }
}

enum Puestos {
    static func leer(_ puestos: [String: String], _ formato: Formato) -> Posicion? {
        guard let guardado = puestos["\(formato.rawValue)"] else { return nil }
        return Posicion(rawValue: guardado)
    }

    /// Tocar el puesto ya elegido lo saca.
    static func tocar(_ puestos: [String: String], _ formato: Formato, _ posicion: Posicion) -> [String: String] {
        var nuevos = puestos
        let clave = "\(formato.rawValue)"
        if nuevos[clave] == posicion.rawValue { nuevos[clave] = nil } else { nuevos[clave] = posicion.rawValue }
        return nuevos
    }

    /// Los perfiles viejos tenían un solo puesto para todo.
    static func desde(_ posicion: Posicion) -> [String: String] {
        var puestos: [String: String] = [:]
        for formato in Formato.allCases {
            if let igual = formato.posiciones.first(where: { $0.linea == posicion.linea }) {
                puestos["\(formato.rawValue)"] = igual.rawValue
            }
        }
        return puestos
    }
}

/// Perfil público de otro jugador.
struct Jugador: Identifiable, Codable, Hashable {
    var id: String
    var nombre: String
    var puestos: [String: String]
    var zona: String
    var presentacion: String

    func puesto(_ formato: Formato) -> Posicion? { Puestos.leer(puestos, formato) }
}

/// Todo lo que la app guarda.
struct Datos: Codable {
    var perfil: Perfil
    var partidos: [Partido]
    var solicitudes: [Solicitud]
    var mensajes: [Mensaje]
    var jugadores: [Jugador]
}

enum FiltroDia: String, CaseIterable, Identifiable, Hashable {
    case cualquiera = "Cualquier día"
    case hoy = "Hoy"
    case manana = "Mañana"
    case semana = "Próximos 7 días"

    var id: String { rawValue }
}

enum FiltroFranja: String, CaseIterable, Identifiable, Hashable {
    case cualquiera = "Cualquier hora"
    case manana = "Antes de las 13"
    case tarde = "De 13 a 19"
    case noche = "Después de las 19"

    var id: String { rawValue }
}

struct Filtros: Hashable {
    /// Dónde mirar. nil es la zona del perfil.
    var lugar: Lugar? = nil
    var formato: Formato? = nil
    var linea: Linea? = nil
    /// Solo partidos donde falta alguien en mi puesto.
    var paraMi: Bool = false
    var dia: FiltroDia = .cualquiera
    var franja: FiltroFranja = .cualquiera
}

enum Fechas {
    static func hora(_ fecha: Date) -> String { formatear(fecha, "HH:mm") }

    static func dia(_ fecha: Date) -> String {
        let calendario = Calendar.current
        let hoy = Date()
        if calendario.isDate(fecha, inSameDayAs: hoy) { return "Hoy" }
        if let manana = calendario.date(byAdding: .day, value: 1, to: hoy), calendario.isDate(fecha, inSameDayAs: manana) { return "Mañana" }
        return formatear(fecha, "EEE d/M").capitalized
    }

    private static func formatear(_ fecha: Date, _ formato: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_AR")
        f.dateFormat = formato
        return f.string(from: fecha)
    }
}
