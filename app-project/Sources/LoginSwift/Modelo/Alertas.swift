import Foundation

/// Alerta guardada: "avisame cuando aparezca un partido así cerca".
/// Se guarda en el teléfono, como los avisos de "falta uno cerca": lo que llega son temas de Firebase de este teléfono.
struct Alerta: Identifiable, Hashable, Codable {
    var id: String
    /// 5, 7 u 11. nil: cualquiera.
    var formato: Int?
    /// Días de la semana, 0 domingo … 6 sábado. Vacío: cualquiera.
    var dias: [Int]
    /// "m" (antes de las 13), "t" (de 13 a 19) o "n" (después de las 19). nil: cualquiera.
    var franja: String?
    /// Puesto que busca (Posicion.rawValue). nil: cualquiera.
    var puesto: String?
    var latitud: Double
    var longitud: Double
    var zona: String
}

/// Temas, nombres y guardado de las alertas.
/// Los temas tienen que dar igual que en servidor-avisos/src/avisos.js (temasAlerta).
enum Alertas {
    /// Hasta 3 alertas por teléfono.
    static let maximo = 3

    /// Nombre corto de cada día, de domingo (0) a sábado (6).
    static let nombresDias: [String] = ["Dom", "Lun", "Mar", "Mié", "Jue", "Vie", "Sáb"]
    /// Orden para mostrarlos: de lunes a domingo.
    static let ordenDias: [Int] = [1, 2, 3, 4, 5, 6, 0]

    static func nombreFranja(_ franja: String?) -> String {
        switch franja {
        case "m": return "antes de las 13"
        case "t": return "de 13 a 19"
        case "n": return "de noche"
        default: return "a cualquier hora"
        }
    }

    /// "Fútbol 5 · Mar y Jue · de noche · busca arquero".
    static func descripcion(_ a: Alerta) -> String {
        var partes: [String] = []
        partes.append(a.formato.map { "Fútbol \($0)" } ?? "Cualquier formato")
        if a.dias.isEmpty {
            partes.append("cualquier día")
        } else {
            let nombres = ordenDias.filter { a.dias.contains($0) }.map { nombresDias[$0] }
            partes.append(nombres.count == 1 ? nombres[0] : nombres.dropLast().joined(separator: ", ") + " y " + (nombres.last ?? ""))
        }
        partes.append(nombreFranja(a.franja))
        if let puesto = a.puesto, let posicion = Posicion(rawValue: puesto) {
            partes.append("busca \(posicion.nombre.lowercased())")
        }
        return partes.joined(separator: " · ")
    }

    /// Temas de una alerta: la casilla del centro y las 8 de alrededor, por cada día elegido.
    static func temas(_ a: Alerta) -> [String] {
        let fila = Cerca.fila(a.latitud)
        let columna = Cerca.columna(a.longitud)
        let formato = a.formato.map { String($0) } ?? "x"
        let dias = a.dias.isEmpty ? ["x"] : a.dias.sorted().map { String($0) }
        let franja = a.franja ?? "x"
        let puesto = a.puesto ?? "x"
        var lista: [String] = []
        for df in -1...1 {
            for dc in -1...1 {
                for dia in dias {
                    lista.append("al_\(fila + df)_\(columna + dc)_\(formato)_\(dia)_\(franja)_\(puesto)")
                }
            }
        }
        return lista
    }

    /// Todos los temas de todas las alertas, sin repetir.
    static func temas(_ lista: [Alerta]) -> [String] {
        var todos: [String] = []
        for alerta in lista {
            for tema in temas(alerta) where !todos.contains(tema) { todos.append(tema) }
        }
        return todos
    }

    /// Las alertas guardadas en este teléfono.
    static var guardadas: [Alerta] {
        get {
            guard let texto = UserDefaults.standard.string(forKey: "one_alertas"), let datos = texto.data(using: .utf8),
                  let lista = try? JSONDecoder().decode([Alerta].self, from: datos) else { return [Alerta]() }
            return lista
        }
        set {
            if let datos = try? JSONEncoder().encode(newValue), let texto = String(data: datos, encoding: .utf8) {
                UserDefaults.standard.set(texto, forKey: "one_alertas")
            }
        }
    }

    /// Temas en los que quedó anotado este teléfono por las alertas.
    static var anotados: [String] {
        get { (UserDefaults.standard.string(forKey: "one_alertas_temas") ?? "").split(separator: ",").map { String($0) } }
        set { UserDefaults.standard.set(newValue.joined(separator: ","), forKey: "one_alertas_temas") }
    }
}
