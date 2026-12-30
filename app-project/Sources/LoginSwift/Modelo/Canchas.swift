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

/// Teléfono y precio de una cancha, cargados por la comunidad (spec 015).
struct DatosCancha: Hashable {
    /// Solo números, con código de país (por ejemplo 5491155554444). Vacío si no se sabe.
    var telefono: String
    /// Precio aproximado por hora en pesos. 0 si no se sabe.
    var precioHora: Int
    var actualizado: Date
}

extension Canchas {
    /// Id del documento: la clave sin espacios ni signos ("Cancha del Parque" → "cancha-del-parque").
    static func idDatos(_ nombre: String) -> String {
        let permitidos = "abcdefghijklmnopqrstuvwxyz0123456789"
        let cambios: [String: String] = ["á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ü": "u", "ñ": "n"]
        var salida = ""
        for letra in clave(nombre).map({ String($0) }) {
            let l = cambios[letra] ?? letra
            if permitidos.contains(l) { salida += l } else if !salida.isEmpty && !salida.hasSuffix("-") { salida += "-" }
        }
        while salida.hasSuffix("-") { salida = String(salida.dropLast()) }
        return String(salida.prefix(80))
    }

    /// Deja solo los números. Si es un celular argentino sin código de país, le agrega el 549.
    static func limpiarTelefono(_ texto: String) -> String {
        var numeros = texto.filter { "0123456789".contains($0) }
        if numeros.hasPrefix("0") { numeros = String(numeros.dropFirst()) }
        if numeros.hasPrefix("15") && numeros.count == 10 { return "" }
        if numeros.count == 10 { numeros = "549" + numeros }
        return (numeros.count >= 8 && numeros.count <= 15) ? numeros : ""
    }

    /// "$ 30.000 la hora".
    static func textoPrecio(_ precio: Int) -> String {
        var cifras = String(precio)
        var partes: [String] = []
        while cifras.count > 3 {
            partes.insert(String(cifras.suffix(3)), at: 0)
            cifras = String(cifras.dropLast(3))
        }
        partes.insert(cifras, at: 0)
        return "$ " + partes.joined(separator: ".") + " la hora"
    }

    /// "hoy", "hace 3 días", "hace 2 meses".
    static func haceCuanto(_ fecha: Date, ahora: Date = Date()) -> String {
        let dias = Int(ahora.timeIntervalSince(fecha) / 86400.0)
        if dias < 1 { return "hoy" }
        if dias == 1 { return "ayer" }
        if dias < 60 { return "hace \(dias) días" }
        return "hace \(dias / 30) meses"
    }

    /// Si los datos tienen más de 6 meses conviene avisar que pueden estar viejos.
    static func viejos(_ datos: DatosCancha, ahora: Date = Date()) -> Bool {
        ahora.timeIntervalSince(datos.actualizado) > 180.0 * 86400.0
    }
}
