import Foundation

/// Una cancha del directorio: sale de los partidos que se arman ahí, o de un patrocinio.
struct Cancha: Identifiable, Hashable {
    var id: String
    var nombre: String
    var zona: String
    var lugar: Coordenada
    /// Partidos que todavía no se jugaron.
    var proximos: Int
    /// Partidos que ya se jugaron (de los que la app conoce).
    var jugados: Int
    /// Si paga para aparecer primero.
    var patrocinio: Patrocinio? = nil
}

enum Canchas {
    /// Hasta cuántos km del centro se listan.
    static let alcanceKm: Double = 15.0

    /// Para juntar "Cancha del Parque" y "cancha del parque ".
    static func clave(_ nombre: String) -> String {
        nombre.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// Directorio de la zona: primero las patrocinadas vigentes, después las que más partidos próximos tienen.
    /// Los partidos privados y de grupos no cuentan: su cancha no se publica.
    static func armar(_ partidos: [Partido], patrocinios: [Patrocinio], centro: Coordenada, ahora: Date = Date()) -> [Cancha] {
        var porClave: [String: Cancha] = [:]
        for partido in partidos where !partido.cancelado && !partido.privado && partido.grupoId.isEmpty {
            let nombre = partido.direccion.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !nombre.isEmpty, centro.distancia(a: partido.lugar) <= alcanceKm else { continue }
            let k = clave(nombre)
            var cancha = porClave[k] ?? Cancha(id: k, nombre: nombre, zona: partido.zona, lugar: partido.lugar, proximos: 0, jugados: 0)
            if partido.fecha > ahora { cancha.proximos += 1 } else { cancha.jugados += 1 }
            porClave[k] = cancha
        }
        for patrocinio in patrocinios where patrocinio.hasta > ahora && centro.distancia(a: patrocinio.lugar) <= max(alcanceKm, patrocinio.alcanceKm) {
            let k = clave(patrocinio.nombre)
            var cancha = porClave[k] ?? Cancha(id: k, nombre: patrocinio.nombre, zona: patrocinio.direccion, lugar: patrocinio.lugar, proximos: 0, jugados: 0)
            cancha.patrocinio = patrocinio
            porClave[k] = cancha
        }
        return Array(porClave.values).sorted { a, b in
            if (a.patrocinio != nil) != (b.patrocinio != nil) { return a.patrocinio != nil }
            if a.proximos != b.proximos { return a.proximos > b.proximos }
            if a.jugados != b.jugados { return a.jugados > b.jugados }
            return centro.distancia(a: a.lugar) < centro.distancia(a: b.lugar)
        }
    }
}
