import Foundation

/// Un jugador que apareció en "Buscar jugadores" para un partido: su perfil, a cuántos km está y de qué lo invitaríamos.
struct JugadorCerca: Identifiable, Hashable {
    var perfil: Perfil
    var km: Int
    var puesto: Posicion
    var id: String { perfil.id }
}

/// Cuentas puras de "Buscar jugadores" (sin red), para poder probarlas.
enum Disponibles {
    /// Máximo de invitaciones por día que puede recibir cada jugador (lo controlan también las reglas).
    static let porDia: Int = 3

    /// La casilla aproximada (unos 5 km de lado) donde está un punto, como "2349_2132".
    static func celda(_ punto: Coordenada) -> String {
        "\(Cerca.fila(punto.latitud))_\(Cerca.columna(punto.longitud))"
    }

    /// La casilla del punto y las 8 de alrededor: donde buscar jugadores para una cancha.
    static func celdasAlrededor(_ punto: Coordenada) -> [String] {
        let f = Cerca.fila(punto.latitud)
        let c = Cerca.columna(punto.longitud)
        var lista: [String] = []
        for df in -1...1 {
            for dc in -1...1 {
                lista.append("\(f + df)_\(c + dc)")
            }
        }
        return lista
    }

    /// Distancia para mostrar: redondeada a km, nunca menos de 1 (no se muestra la ubicación exacta).
    static func distanciaRedondeada(_ km: Double) -> Int {
        max(1, Int(km.rounded()))
    }

    /// Los puestos que todavía le faltan al partido (sin contar los ya invitados a ese puesto).
    static func faltan(_ partido: Partido) -> [Posicion] {
        var lista: [Posicion] = []
        for cupo in partido.cupos {
            let ocupados = partido.aceptados.values.filter { $0 == cupo.posicion.rawValue }.count
            if cupo.cantidad - ocupados > 0 && !lista.contains(cupo.posicion) { lista.append(cupo.posicion) }
        }
        return lista
    }

    /// Quiénes mostrar: aparecen, juegan de un puesto que falta, la cancha queda dentro de su radio,
    /// no están ya en el partido ni invitados, y no hay bloqueo. Ordenados del más cerca al más lejos.
    static func filtrar(perfiles: [Perfil], puestos: [String: [String]], partido: Partido, bloqueados: Set<String>) -> [JugadorCerca] {
        let buscados = faltan(partido)
        var lista: [JugadorCerca] = []
        for perfil in perfiles {
            if perfil.id == partido.organizadorId || bloqueados.contains(perfil.id) { continue }
            if partido.aceptados[perfil.id] != nil || partido.invitados[perfil.id] != nil { continue }
            let suyos: [String] = puestos[perfil.id] ?? []
            guard let puesto = buscados.first(where: { suyos.contains($0.rawValue) }) else { continue }
            let km: Double = perfil.punto.distancia(a: partido.lugar)
            if km > Double(perfil.radioKm) { continue }
            lista.append(JugadorCerca(perfil: perfil, km: distanciaRedondeada(km), puesto: puesto))
        }
        return lista.sorted { $0.km == $1.km ? $0.perfil.nombre < $1.perfil.nombre : $0.km < $1.km }
    }
}
