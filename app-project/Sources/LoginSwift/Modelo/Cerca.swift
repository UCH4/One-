import Foundation

/// Avisos de "falta uno cerca".
/// El mapa se divide en casillas de unos 5 km. Cada teléfono que lo activa se anota en la casilla de su zona
/// y en las 8 de alrededor (un "tema" de Firebase Cloud Messaging por casilla). Cuando quien organiza pide ayuda,
/// el servidor de avisos manda un solo aviso al tema de la casilla de la cancha.
/// La cuenta tiene que dar igual que en servidor-avisos/src/avisos.js (temaCerca).
enum Cerca {
    /// Tamaño de cada casilla, en grados.
    static let paso: Double = 0.05

    /// Por ahora solo Android recibe avisos push.
    static var disponible: Bool {
        #if SKIP
        return true
        #else
        return false
        #endif
    }

    /// Lo elige cada uno en Configurar. Se guarda en el teléfono porque los temas son de cada teléfono.
    static var activado: Bool {
        get { UserDefaults.standard.bool(forKey: "one_cerca") }
        set { UserDefaults.standard.set(newValue, forKey: "one_cerca") }
    }

    /// Ya le preguntamos si lo quiere (el cartel del mapa sale una sola vez).
    static var preguntado: Bool {
        get { UserDefaults.standard.bool(forKey: "one_cerca_preguntado") }
        set { UserDefaults.standard.set(newValue, forKey: "one_cerca_preguntado") }
    }

    /// Para qué puestos está disponible. Vacío: cualquiera (le llegan todos los avisos de la zona).
    static var puestos: [Posicion] {
        get { (UserDefaults.standard.string(forKey: "one_cerca_puestos") ?? "").split(separator: ",").compactMap { Posicion(rawValue: String($0)) } }
        set { UserDefaults.standard.set(newValue.map { $0.rawValue }.joined(separator: ","), forKey: "one_cerca_puestos") }
    }

    /// Temas en los que quedó anotado este teléfono, para poder sacarlo después.
    static var anotados: [String] {
        get { (UserDefaults.standard.string(forKey: "one_cerca_temas") ?? "").split(separator: ",").map { String($0) } }
        set { UserDefaults.standard.set(newValue.joined(separator: ","), forKey: "one_cerca_temas") }
    }

    /// Número de fila y de columna de la casilla donde cae un punto.
    static func fila(_ latitud: Double) -> Int { Int(floor((latitud + 90.0) / paso)) }
    static func columna(_ longitud: Double) -> Int { Int(floor((longitud + 180.0) / paso)) }

    /// Tema de una casilla: "cerca_1107_2432".
    static func tema(fila: Int, columna: Int) -> String { "cerca_\(fila)_\(columna)" }

    /// Temas de la zona, para los puestos elegidos: "cerca_1107_2432_arquero". Sin puestos, los de siempre (cualquiera).
    static func temas(_ punto: Coordenada, puestos: [Posicion]) -> [String] {
        let base = temas(punto)
        guard !puestos.isEmpty else { return base }
        return base.flatMap { tema in puestos.map { "\(tema)_\($0.rawValue)" } }
    }

    /// La casilla del punto y las 8 de alrededor.
    static func temas(_ punto: Coordenada) -> [String] {
        let f = fila(punto.latitud)
        let c = columna(punto.longitud)
        var lista: [String] = []
        for df in -1...1 {
            for dc in -1...1 {
                lista.append(tema(fila: f + df, columna: c + dc))
            }
        }
        return lista
    }
}
