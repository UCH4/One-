import Foundation

// MARK: Torneos

/// En qué etapa está un torneo.
enum EstadoTorneo: String, Codable, Hashable {
    // Se anotan equipos y jugadores.
    case inscripcion
    // Ya hay fixture: se cargan resultados.
    case jugando
    case terminado
    case cancelado

    var nombre: String {
        switch self {
        case .inscripcion: return "Inscripción abierta"
        case .jugando: return "En juego"
        case .terminado: return "Terminado"
        case .cancelado: return "Cancelado"
        }
    }
}

/// Un partido del fixture. Sin goles, todavía no se jugó.
struct PartidoTorneo: Identifiable, Codable, Hashable {
    var id: String
    // Número de fecha: 1, 2, 3...
    var ronda: Int
    // Id de cada equipo.
    var local: String
    var visitante: String
    var golesLocal: Int? = nil
    var golesVisitante: Int? = nil

    var jugado: Bool { golesLocal != nil && golesVisitante != nil }
    // Semis y final van después de la liga, con ronda 100 y 101.
    var esFaseFinal: Bool { ronda >= Fixture.rondaSemi }
    // Quién pasó (solo en fase final, donde no hay empate).
    var ganador: String? {
        guard let gl = golesLocal, let gv = golesVisitante, gl != gv else { return nil }
        return gl > gv ? local : visitante
    }
}

/// Liga todos contra todos. El fixture y los resultados los carga el organizador.
struct Torneo: Identifiable, Codable, Hashable {
    var id: String
    var nombre: String
    var formato: Formato
    var zona: String
    var lugar: Coordenada
    // Cuándo arranca.
    var fecha: Date
    var organizadorId: String
    var organizadorNombre: String
    // Entre 3 y 8 equipos.
    var maxEquipos: Int
    var estado: EstadoTorneo = .inscripcion
    var partidos: [PartidoTorneo] = []
    // Abierto, femenino o mixto.
    var tipo: TipoPartido = .abierto

    /// "Fútbol 5 · Femenino" (abierto no se aclara).
    var formatoYTipo: String { tipo == .abierto ? formato.nombre : "\(formato.nombre) · \(tipo.nombre)" }
}

/// Un equipo anotado. Su id es el de su capitán: así cada uno puede anotar uno solo.
struct Equipo: Identifiable, Codable, Hashable {
    var id: String
    var torneoId: String
    // El capitán es el inscripto con el mismo id que el equipo.
    var nombre: String
}

/// Un jugador anotado en un torneo. Con equipo vacío, está suelto y el organizador lo ubica.
struct Inscripto: Identifiable, Codable, Hashable {
    // Su id es el de la cuenta.
    var id: String
    var torneoId: String
    var nombre: String
    var equipo: String
}

/// Una fila de la tabla de posiciones.
struct FilaTabla: Identifiable, Hashable {
    var id: String
    var nombre: String
    var jugados: Int = 0
    var ganados: Int = 0
    var empatados: Int = 0
    var perdidos: Int = 0
    var golesAFavor: Int = 0
    var golesEnContra: Int = 0

    var puntos: Int { ganados * 3 + empatados }
    var diferencia: Int { golesAFavor - golesEnContra }
}

enum Fixture {
    /// Todos contra todos, una vez. Método del círculo: uno queda fijo y los demás giran.
    static func armar(_ equipos: [String]) -> [PartidoTorneo] {
        // Con cantidad impar, uno descansa cada fecha: se agrega un lugar vacío.
        var lista = equipos
        if lista.count % 2 == 1 { lista.append("") }
        let cantidad = lista.count
        guard cantidad >= 2 else { return [] }
        var partidos: [PartidoTorneo] = []
        for ronda in 0..<(cantidad - 1) {
            for i in 0..<(cantidad / 2) {
                let a = lista[i]
                let b = lista[cantidad - 1 - i]
                // El que juega contra el lugar vacío, descansa.
                if a.isEmpty || b.isEmpty { continue }
                // Alterna quién es local para que no sea siempre el mismo.
                let local = (ronda + i) % 2 == 0 ? a : b
                let visitante = local == a ? b : a
                partidos.append(PartidoTorneo(id: "f\(ronda + 1)-\(i + 1)", ronda: ronda + 1, local: local, visitante: visitante))
            }
            // Gira todos menos el primero: el último pasa al segundo lugar.
            let ultimo = lista.removeLast()
            lista.insert(ultimo, at: 1)
        }
        return partidos
    }

    /// Cuántas fechas y partidos tiene una liga de tantos equipos (con impar, uno descansa cada fecha).
    static func resumen(_ cantidad: Int) -> (fechas: Int, partidos: Int, porEquipo: Int) {
        guard cantidad >= 2 else { return (0, 0, 0) }
        let fechas = cantidad % 2 == 0 ? cantidad - 1 : cantidad
        return (fechas, cantidad * (cantidad - 1) / 2, cantidad - 1)
    }

    /// Día estimado de cada fecha: una por semana desde que arranca el torneo.
    static func diaDeFecha(_ ronda: Int, inicio: Date) -> Date {
        inicio.addingTimeInterval(Double(max(0, ronda - 1)) * 7.0 * 86400.0)
    }

    /// Llave final si la liga terminara hoy: con 4 o más, semis 1° vs 4° y 2° vs 3°; con 2 o 3, final 1° vs 2°.
    static func llave(_ tabla: [FilaTabla]) -> [[String]] {
        if tabla.count >= 4 { return [[tabla[0].id, tabla[3].id], [tabla[1].id, tabla[2].id]] }
        if tabla.count >= 2 { return [[tabla[0].id, tabla[1].id]] }
        return []
    }

    static let rondaSemi = 100
    static let rondaFinal = 101

    /// Nombre de cada fecha para mostrar.
    static func nombreRonda(_ ronda: Int) -> String {
        if ronda == rondaSemi { return "Semifinales" }
        if ronda == rondaFinal { return "Final" }
        return "Fecha \(ronda)"
    }

    /// Día estimado también para semis y final: una semana después de la última fecha.
    static func dia(_ ronda: Int, partidos: [PartidoTorneo], inicio: Date) -> Date {
        guard ronda >= rondaSemi else { return diaDeFecha(ronda, inicio: inicio) }
        let ultima = partidos.filter { !$0.esFaseFinal }.map { $0.ronda }.max() ?? 0
        return diaDeFecha(ultima + 1 + (ronda - rondaSemi), inicio: inicio)
    }

    /// Partidos de la fase final con la tabla de la liga: semis, o final directa con 2 o 3 equipos.
    static func faseFinal(_ tabla: [FilaTabla]) -> [PartidoTorneo] {
        let cruces = llave(tabla)
        if cruces.count == 2 {
            return [PartidoTorneo(id: "s1", ronda: rondaSemi, local: cruces[0][0], visitante: cruces[0][1]),
                    PartidoTorneo(id: "s2", ronda: rondaSemi, local: cruces[1][0], visitante: cruces[1][1])]
        }
        if cruces.count == 1 { return [PartidoTorneo(id: "final", ronda: rondaFinal, local: cruces[0][0], visitante: cruces[0][1])] }
        return []
    }

    /// Si ya se jugaron las dos semis y falta la final, la devuelve.
    static func finalPendiente(_ partidos: [PartidoTorneo]) -> PartidoTorneo? {
        guard !partidos.contains(where: { $0.ronda == rondaFinal }),
              let s1 = partidos.first(where: { $0.id == "s1" })?.ganador,
              let s2 = partidos.first(where: { $0.id == "s2" })?.ganador else { return nil }
        return PartidoTorneo(id: "final", ronda: rondaFinal, local: s1, visitante: s2)
    }

    /// Si los capitanes de los dos equipos cargaron lo mismo, ese resultado.
    static func coinciden(_ partido: PartidoTorneo, _ cargados: [ResultadoCapitan]) -> (Int, Int)? {
        guard let a = cargados.first(where: { $0.partidoId == partido.id && $0.equipo == partido.local }),
              let b = cargados.first(where: { $0.partidoId == partido.id && $0.equipo == partido.visitante }),
              a.golesLocal == b.golesLocal, a.golesVisitante == b.golesVisitante else { return nil }
        return (a.golesLocal, a.golesVisitante)
    }

    /// Campeón: el ganador de la final.
    static func campeon(_ partidos: [PartidoTorneo]) -> String? {
        partidos.first(where: { $0.ronda == rondaFinal })?.ganador
    }

    /// Ordena por puntos, después diferencia de gol, goles a favor y nombre.
    static func tabla(_ equipos: [Equipo], _ partidos: [PartidoTorneo]) -> [FilaTabla] {
        var filas: [String: FilaTabla] = [:]
        for equipo in equipos { filas[equipo.id] = FilaTabla(id: equipo.id, nombre: equipo.nombre) }
        for partido in partidos where !partido.esFaseFinal {
            guard let gl = partido.golesLocal, let gv = partido.golesVisitante,
                  var local = filas[partido.local], var visitante = filas[partido.visitante] else { continue }
            local.jugados += 1
            visitante.jugados += 1
            local.golesAFavor += gl
            local.golesEnContra += gv
            visitante.golesAFavor += gv
            visitante.golesEnContra += gl
            if gl > gv {
                local.ganados += 1
                visitante.perdidos += 1
            } else if gl < gv {
                visitante.ganados += 1
                local.perdidos += 1
            } else {
                local.empatados += 1
                visitante.empatados += 1
            }
            filas[partido.local] = local
            filas[partido.visitante] = visitante
        }
        return Array(filas.values).sorted { a, b in
            if a.puntos != b.puntos { return a.puntos > b.puntos }
            if a.diferencia != b.diferencia { return a.diferencia > b.diferencia }
            if a.golesAFavor != b.golesAFavor { return a.golesAFavor > b.golesAFavor }
            return a.nombre < b.nombre
        }
    }
}

// MARK: Ranking

/// Los partidos jugados de una persona.
struct Puntaje: Identifiable, Hashable {
    var id: String
    var nombre: String
    var zona: String
    // Municipio o partido de la provincia, para el ranking por zona.
    var municipio: String
    var partidos: Int
    // Posición que más jugó, o nil si solo organizó.
    var posicion: Posicion?
}

/// Datos mínimos de un perfil para el ranking.
/// Lo que se trae para el ranking: los partidos de la temporada, quiénes jugaron y quiénes faltaron.
struct DatosRanking {
    var partidos: [Partido]
    var fichas: [FichaRanking]
    var noVinieron: Set<String>
}

struct FichaRanking: Hashable {
    var id: String
    var nombre: String
    var zona: String
}

enum Ranking {
    /// El ranking cuenta la temporada: los partidos de los últimos 90 días.
    static let diasTemporada: Double = 90.0
    /// Cada partido ya jugado y no cancelado suma uno al organizador y a cada aceptado.
    /// noVinieron: "partido_jugador" de quienes el organizador marcó que faltaron. Esos no suman.
    static func calcular(partidos: [Partido], perfiles: [FichaRanking], noVinieron: Set<String>, ahora: Date = Date()) -> [Puntaje] {
        var cuenta: [String: Int] = [:]
        // Cuántas veces jugó cada posición: "uid|posicion" -> veces.
        var veces: [String: Int] = [:]
        for partido in partidos where !partido.cancelado && partido.fecha < ahora {
            cuenta[partido.organizadorId] = (cuenta[partido.organizadorId] ?? 0) + 1
            for (jugador, posicion) in partido.aceptados where jugador != partido.organizadorId && !noVinieron.contains(partido.id + "_" + jugador) {
                cuenta[jugador] = (cuenta[jugador] ?? 0) + 1
                let clave = "\(jugador)|\(posicion)"
                veces[clave] = (veces[clave] ?? 0) + 1
            }
        }
        var resultado: [Puntaje] = []
        // Solo quien tiene perfil: así no aparecen cuentas borradas.
        for perfil in perfiles {
            guard let total = cuenta[perfil.id], total > 0 else { continue }
            var mejor: Posicion? = nil
            var maximo = 0
            for posicion in Posicion.allCases {
                let n = veces["\(perfil.id)|\(posicion.rawValue)"] ?? 0
                if n > maximo {
                    maximo = n
                    mejor = posicion
                }
            }
            resultado.append(Puntaje(id: perfil.id, nombre: perfil.nombre, zona: perfil.zona, municipio: municipio(perfil.zona), partidos: total, posicion: mejor))
        }
        return resultado.sorted { a, b in a.partidos != b.partidos ? a.partidos > b.partidos : a.nombre < b.nombre }
    }

    /// Equipo de la semana del barrio: los 5 que más jugaron en los últimos 7 días, en ese municipio.
    static func semana(partidos: [Partido], perfiles: [FichaRanking], noVinieron: Set<String>, municipio: String, ahora: Date = Date()) -> [Puntaje] {
        let desde = ahora.addingTimeInterval(-7.0 * 86400.0)
        let deLaSemana = partidos.filter { $0.fecha > desde && !$0.privado && $0.grupoId.isEmpty }
        let lista = calcular(partidos: deLaSemana, perfiles: perfiles, noVinieron: noVinieron, ahora: ahora)
        return Array(lista.filter { $0.municipio == municipio }.prefix(5))
    }

    /// "Burzaco" -> "Almirante Brown". Si no la conoce, devuelve la zona tal cual.
    static func municipio(_ zona: String) -> String {
        let buscada = Localidades.simple(zona)
        if let localidad = Localidades.todas.first(where: { Localidades.simple($0.nombre) == buscada }) { return localidad.partido }
        return zona
    }
}

/// Un capitán invita a alguien que se anotó sin equipo. El id junta equipo y jugador: una sola por par.
/// Lo que carga el capitán de un equipo sobre su partido. Si los dos capitanes coinciden, queda.
struct ResultadoCapitan: Identifiable, Hashable {
    var torneoId: String
    var partidoId: String
    // Id del equipo, que es el de su capitán.
    var equipo: String
    var golesLocal: Int
    var golesVisitante: Int

    var id: String { partidoId + "_" + equipo }
}

struct Invitacion: Identifiable, Hashable {
    var torneoId: String
    // Id del equipo, que es el de su capitán.
    var equipo: String
    var jugador: String
    var nombreEquipo: String

    var id: String { equipo + "_" + jugador }
}

/// Por qué se anota una falta.
enum TipoFalta: String, Hashable {
    // Se bajó entre 24 y 12 horas antes.
    case aviso24
    // Se bajó entre 12 y 4 horas antes.
    case aviso12
    // Se bajó entre 4 y 2 horas antes.
    case tarde
    // El organizador marcó que no fue.
    case noVino

    /// Cuánto pesa en la reputación. REP baja 3 por punto: −3, −6, −12 y −24.
    var puntos: Int {
        switch self {
        case .aviso24: return 1
        case .aviso12: return 2
        case .tarde: return 4
        case .noVino: return 8
        }
    }
}

/// Una falta de un jugador en un partido. Una sola por par: el id es partido_jugador.
struct Falta: Identifiable, Hashable {
    var partidoId: String
    var jugadorId: String
    var tipo: TipoFalta
    var fecha: Date

    var id: String { partidoId + "_" + jugadorId }
}

/// Lo que ven los organizadores antes de aceptar a alguien.
struct Reputacion: Hashable {
    var conAviso: Int = 0
    var tarde: Int = 0
    var noVino: Int = 0
    /// Suma de lo que pesa cada falta (TipoFalta.puntos).
    var puntos: Int = 0

    /// Cada falta deja de contar a los 60 días: la reputación siempre se puede levantar.
    static let diasQueCuenta: Double = 60.0

    init(_ faltas: [Falta], ahora: Date = Date()) {
        let desde = ahora.addingTimeInterval(-Reputacion.diasQueCuenta * 24.0 * 3600.0)
        let vigentes = faltas.filter { $0.fecha > desde }
        conAviso = vigentes.filter { $0.tipo == .aviso24 || $0.tipo == .aviso12 }.count
        tarde = vigentes.filter { $0.tipo == .tarde }.count
        noVino = vigentes.filter { $0.tipo == .noVino }.count
        puntos = vigentes.reduce(0) { $0 + $1.tipo.puntos }
    }

    /// REP de la carta, de 0 a 99: cada punto de falta resta 3.
    var rep: Int { max(0, 99 - puntos * 3) }

    /// Va bien: hasta una baja tarde (REP 87 o más).
    var buena: Bool { puntos <= 4 }

    var titulo: String {
        if puntos == 0 { return "Siempre cumple" }
        if puntos <= 4 { return "Cumple casi siempre" }
        if puntos <= 12 { return "A veces falla" }
        return "Falla seguido"
    }

    var detalle: String {
        if puntos == 0 { return "Nunca se bajó tarde ni faltó." }
        var partes: [String] = []
        if conAviso > 0 { partes.append(conAviso == 1 ? "1 baja con poco aviso" : "\(conAviso) bajas con poco aviso") }
        if tarde > 0 { partes.append(tarde == 1 ? "1 baja tarde" : "\(tarde) bajas tarde") }
        if noVino > 0 { partes.append(noVino == 1 ? "1 vez no fue" : "\(noVino) veces no fue") }
        return partes.joined(separator: " · ") + ". Cada falta se borra a los 60 días."
    }
}
