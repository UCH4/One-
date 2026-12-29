import Foundation

/// Un grupo fijo, como "Los del martes": siempre la misma gente, con chat propio.
/// Sus partidos solo los ven quienes están en el grupo.
struct Grupo: Identifiable, Hashable {
    var id: String
    var nombre: String
    /// Quien lo creó: es el único que suma o saca gente.
    var duenoId: String
    /// Integrantes: id -> nombre. Quien lo creó también está.
    var miembros: [String: String]
    /// Invitados que todavía no aceptaron: id -> nombre. Entran solo si aceptan.
    var invitados: [String: String] = [:]
    /// Código del link de invitación (10 letras y números). Vacío hasta que el dueño lo pide.
    var codigo: String = ""

    static func nuevoCodigo() -> String {
        let letras: [String] = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".map { String($0) }
        var c: String = ""
        for _ in 0..<10 { c += letras[Int.random(in: 0..<letras.count)] }
        return c
    }

    /// El código del link "…/g/CODIGO" (o onefutbol://grupo/CODIGO). nil si no es uno.
    static func codigoDeEnlace(_ enlace: String) -> String? {
        let partes = enlace.split(separator: "/").map { String($0) }
        guard let i = partes.lastIndex(where: { $0 == "g" || $0 == "grupo" }), i + 1 < partes.count else { return nil }
        let codigo = (partes[i + 1].split(separator: "?").first.map { String($0) } ?? "").uppercased()
        let permitidos = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        guard codigo.count == 10 else { return nil }
        for letra in codigo where !permitidos.contains(letra) { return nil }
        return codigo
    }

    /// Integrantes por nombre, para mostrar.
    var personas: [Persona] {
        miembros.map { Persona(id: $0.key, nombre: $0.value) }.sorted { $0.nombre < $1.nombre }
    }

    /// Las reglas aceptan hasta 40.
    static let maximo = 40
}

/// El voto a la figura de un partido. Cada uno vota una vez por partido (y lo puede cambiar).
struct Voto: Identifiable, Hashable {
    var partidoId: String
    var votante: String
    var elegido: String

    var id: String { partidoId + "_" + votante }

    /// Hasta cuántos días después del partido se puede votar.
    static let dias = 7.0
}

/// Números de una persona para su perfil.
struct Estadisticas: Hashable {
    var jugados: Int = 0
    var organizados: Int = 0
    /// Puesto en el que más jugó, si jugó alguno.
    var puestoFavorito: Posicion? = nil
    /// Votos de figura que recibió.
    var votosFigura: Int = 0
    /// En cuántos puestos distintos jugó.
    var puestosDistintos: Int = 0
    /// En cuántos formatos (5, 7, 11) jugó.
    var formatosDistintos: Int = 0
    /// Partidos jugados que empezaban a las 22 o más tarde.
    var nocturnos: Int = 0
    // Partidos donde hizo check-in en la cancha.
    var llegadas: Int = 0
    /// Semanas seguidas jugando, contando esta (o la pasada, si esta todavía no jugó).
    var racha: Int = 0
    /// La racha más larga que tuvo.
    var mejorRacha: Int = 0
    /// Ya jugó esta semana (si no, la racha está en juego).
    var jugoEstaSemana: Bool = false

    /// Número de semana, de lunes a domingo, en hora de Argentina (UTC−3).
    static func semana(_ fecha: Date) -> Int {
        Int(floor((fecha.timeIntervalSince1970 - 3.0 * 3600.0 + 3.0 * 86400.0) / (7.0 * 86400.0)))
    }

    /// Racha actual y la mejor, según las semanas en que jugó.
    static func rachas(_ semanas: Set<Int>, ahora: Date) -> (actual: Int, mejor: Int) {
        let hoy = semana(ahora)
        var actual = 0
        var s = semanas.contains(hoy) ? hoy : hoy - 1
        while semanas.contains(s) {
            actual += 1
            s -= 1
        }
        var mejor = 0
        var seguidas = 0
        var anterior = Int.min
        for x in semanas.sorted() {
            seguidas = (x == anterior + 1) ? seguidas + 1 : 1
            anterior = x
            mejor = max(mejor, seguidas)
        }
        return (actual, mejor)
    }

    /// Cuenta los partidos ya jugados donde estuvo, como jugador o como organizador.
    static func calcular(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> Estadisticas {
        var resultado = Estadisticas()
        var porPuesto: [Posicion: Int] = [:]
        var formatos: Set<Int> = []
        var semanas: Set<Int> = []
        for partido in partidos where !partido.cancelado && partido.fecha < ahora {
            var jugo: Posicion? = nil
            if partido.organizadorId == yo {
                resultado.organizados += 1
                jugo = Posicion(rawValue: partido.puestoOrganizador)
            } else {
                jugo = Posicion(rawValue: partido.aceptados[yo] ?? "")
            }
            if let puesto = jugo {
                resultado.jugados += 1
                porPuesto[puesto] = (porPuesto[puesto] ?? 0) + 1
                formatos.insert(partido.formato.rawValue)
                if Calendar.current.component(.hour, from: partido.fecha) >= 22 { resultado.nocturnos += 1 }
                if partido.llegaron[yo] == true { resultado.llegadas += 1 }
                semanas.insert(Estadisticas.semana(partido.fecha))
            }
        }
        let r = Estadisticas.rachas(semanas, ahora: ahora)
        resultado.racha = r.actual
        resultado.mejorRacha = r.mejor
        resultado.jugoEstaSemana = semanas.contains(Estadisticas.semana(ahora))
        resultado.puestosDistintos = porPuesto.count
        resultado.formatosDistintos = formatos.count
        // El más jugado; si empatan, el primero en la lista de puestos, para que no cambie solo.
        var mejor = 0
        for posicion in Posicion.allCases {
            let veces = porPuesto[posicion] ?? 0
            if veces > mejor {
                mejor = veces
                resultado.puestoFavorito = posicion
            }
        }
        return resultado
    }
}

/// Reparte a los que juegan en dos equipos parejos.
enum EquiposParejos {
    /// Nombres de los dos equipos.
    static let nombres = ["Claros", "Oscuros"]

    /// Línea de cada puesto: 0 arco, 1 defensa, 2 medio, 3 ataque.
    static func linea(_ posicion: Posicion?) -> Int {
        guard let posicion else { return 2 }
        switch posicion {
        case .arquero: return 0
        case .cierre, .defensor, .central, .lateral, .lateralDerecho, .lateralIzquierdo: return 1
        case .ala, .mediocampista, .volante, .volanteCentral, .volanteDerecho, .volanteIzquierdo, .enganche: return 2
        case .pivot, .delantero, .extremoDerecho, .extremoIzquierdo: return 3
        }
    }

    /// jugadores: id -> nombre interno del puesto ("" si no se sabe). puntos: cuánto rinde cada uno (votos de figura), para separar a los mejores.
    /// Recorre línea por línea y le da cada jugador al equipo que tiene menos gente (y, si empatan, menos puntos).
    static func armar(_ jugadores: [String: String], puntos: [String: Int]) -> [String: Int] {
        var equipo: [String: Int] = [:]
        var cantidad = [0, 0]
        var fuerza = [0, 0]
        let ordenados = jugadores.keys.sorted { a, b in
            let la = linea(Posicion(rawValue: jugadores[a] ?? ""))
            let lb = linea(Posicion(rawValue: jugadores[b] ?? ""))
            if la != lb { return la < lb }
            let pa = puntos[a] ?? 0
            let pb = puntos[b] ?? 0
            if pa != pb { return pa > pb }
            return a < b
        }
        for id in ordenados {
            let destino: Int
            if cantidad[0] != cantidad[1] {
                destino = cantidad[0] < cantidad[1] ? 0 : 1
            } else {
                destino = fuerza[0] <= fuerza[1] ? 0 : 1
            }
            equipo[id] = destino
            cantidad[destino] += 1
            fuerza[destino] += puntos[id] ?? 0
        }
        return equipo
    }
}

/// Cómo salió un partido: lo carga quien organiza y lo validan los que jugaron.
struct Resultado: Hashable {
    var partidoId: String
    /// Goles de cada equipo: Claros y Oscuros, o este equipo y el rival en un vs.
    var golesA: Int
    var golesB: Int
    /// Quién hizo goles: id -> cantidad.
    var goles: [String: Int]
    var comentario: String
    /// Cada cambio sube la versión: las validaciones de antes dejan de contar.
    var version: Int

    /// Cuántos "de acuerdo" hacen falta para que cuente en el historial.
    static let validacionesNecesarias = 2
}

/// "Fui y el resultado es correcto" (o no) de alguien que jugó.
struct Validacion: Hashable {
    var jugadorId: String
    var deAcuerdo: Bool
    var version: Int
}

/// Un resultado con sus validaciones.
struct ResultadoCargado: Hashable {
    var resultado: Resultado
    var validaciones: [Validacion]

    /// Cuenta en el historial cuando bastantes jugadores dijeron que es correcto, en la versión actual.
    var validado: Bool {
        validaciones.filter { $0.deAcuerdo && $0.version == resultado.version }.count >= Resultado.validacionesNecesarias
    }

    /// Cuántos dijeron que no es correcto, en la versión actual.
    var enContra: Int {
        validaciones.filter { !$0.deAcuerdo && $0.version == resultado.version }.count
    }
}

/// Nivel de la carta de jugador, según su media.
enum NivelCarta: String, Hashable {
    case debut = "Debut"
    case titular = "Titular"
    case crack = "Crack"
}

/// Los números de la carta de jugador: una media de 40 a 99 que sube jugando, organizando
/// y siendo figura, y baja con las faltas.
struct Carta: Hashable {
    var media: Int
    var nivel: NivelCarta
    /// Reputación de 0 a 99: 99 es que nunca faltó ni llegó tarde.
    var rep: Int

    static func calcular(_ e: Estadisticas, puntosFaltas: Int) -> Carta {
        var media = 50
        media += min(25, e.jugados)
        media += min(10, e.organizados * 2)
        media += min(12, e.votosFigura * 3)
        if puntosFaltas == 0 {
            if e.jugados > 0 { media += 2 }
        } else {
            media -= min(15, puntosFaltas)
        }
        media = max(40, min(99, media))
        let nivel: NivelCarta = media >= 80 ? NivelCarta.crack : (media >= 62 ? NivelCarta.titular : NivelCarta.debut)
        return Carta(media: media, nivel: nivel, rep: max(0, 99 - puntosFaltas * 3))  // igual que Reputacion.rep
    }
}

/// Tabla de goleadores: suma los goles de cada uno en una lista de resultados.
enum Goleadores {
    static func calcular(_ resultados: [Resultado]) -> [(id: String, goles: Int)] {
        var suma: [String: Int] = [:]
        for r in resultados {
            for (id, n) in r.goles where n > 0 { suma[id] = (suma[id] ?? 0) + n }
        }
        return suma.map { (id: $0.key, goles: $0.value) }.sorted { $0.goles != $1.goles ? $0.goles > $1.goles : $0.id < $1.id }
    }
}

/// "Tu mes en One": lo que jugaste en los últimos 30 días, para compartir.
struct ResumenMes: Hashable {
    var jugados: Int = 0
    var organizados: Int = 0
    var goles: Int = 0
    var canchas: Int = 0
    /// Con quién más jugaste (id), si repetiste con alguien.
    var companero: String = ""
    var vecesCompanero: Int = 0

    static let dias: Double = 30.0

    static func calcular(_ partidos: [Partido], goles: [String: [String: Int]], yo: String, ahora: Date = Date()) -> ResumenMes {
        var r = ResumenMes()
        var lugares: Set<String> = []
        var con: [String: Int] = [:]
        let desde = ahora.addingTimeInterval(-dias * 86400.0)
        for p in partidos where !p.cancelado && p.fecha < ahora && p.fecha > desde {
            let organizo = p.organizadorId == yo
            let jugo = p.aceptados[yo] != nil || (organizo && !p.puestoOrganizador.isEmpty)
            if organizo { r.organizados += 1 }
            guard jugo else { continue }
            r.jugados += 1
            lugares.insert(p.direccion.lowercased())
            r.goles += goles[p.id]?[yo] ?? 0
            var otros = Array(p.aceptados.keys)
            if !p.puestoOrganizador.isEmpty { otros.append(p.organizadorId) }
            for id in otros where id != yo { con[id] = (con[id] ?? 0) + 1 }
        }
        r.canchas = lugares.count
        if let mejor = con.sorted(by: { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }).first, mejor.value >= 2 {
            r.companero = mejor.key
            r.vecesCompanero = mejor.value
        }
        return r
    }
}

/// Encuesta en un grupo: "¿Quién va el jueves?". Cada integrante vota una opción y la puede cambiar.
struct Encuesta: Identifiable, Hashable {
    var id: String
    var grupoId: String
    var autorId: String
    var autorNombre: String
    var pregunta: String
    var opciones: [String]
    /// Quién votó qué: id -> número de opción.
    var votos: [String: Int] = [:]
    var fecha: Date
    /// Votación de día y hora: un horario por opción (vacío en las encuestas comunes).
    var horarios: [Date] = []
    /// La cerró quien la creó: ya no se vota.
    var cerrada: Bool = false

    /// Un horario que ya pasó no sirve: no se puede votar ni armar.
    func vencida(_ opcion: Int, ahora: Date = Date()) -> Bool {
        esHorario && opcion >= 0 && opcion < horarios.count && horarios[opcion] <= ahora
    }

    /// Se puede votar: no la cerraron, no pasaron los 7 días y (si es de horario) queda algún horario por delante.
    func abierta(ahora: Date = Date()) -> Bool {
        if cerrada || ahora > fecha.addingTimeInterval(Encuesta.dias * 86400.0) { return false }
        if esHorario { return horarios.contains(where: { $0 > ahora }) }
        return true
    }

    /// La ganadora que todavía sirve para armar el partido (horario por delante). Nil si no hay.
    func ganadoraVigente(ahora: Date = Date()) -> Int? {
        guard let g = ganadora(), !vencida(g, ahora: ahora) else { return nil }
        return g
    }

    /// Es una votación para elegir cuándo jugar.
    var esHorario: Bool { !horarios.isEmpty && horarios.count == opciones.count }

    /// La opción con más votos. Si hay empate, la que es antes. Nil si nadie votó.
    func ganadora() -> Int? {
        var mejor: Int? = nil
        for i in 0..<opciones.count {
            let n = cuantos(i)
            if n == 0 { continue }
            if let m = mejor {
                let nm = cuantos(m)
                if n > nm || (n == nm && i < horarios.count && m < horarios.count && horarios[i] < horarios[m]) { mejor = i }
            } else {
                mejor = i
            }
        }
        return mejor
    }

    /// Cómo se lee un horario en la opción: "jue 15/1 · 21:00".
    static func textoHorario(_ fecha: Date) -> String {
        String("\(Fechas.dia(fecha)) · \(Fechas.hora(fecha))".prefix(40))
    }

    /// De 2 a 4 horarios distintos, todos en el futuro.
    static func horariosValidos(_ horarios: [Date], ahora: Date = Date()) -> Bool {
        let textos = Set(horarios.map { textoHorario($0) })
        return horarios.count >= 2 && horarios.count <= 4 && textos.count == horarios.count && !horarios.contains(where: { $0 <= ahora })
    }

    /// Se muestran una semana.
    static let dias: Double = 7.0

    func cuantos(_ opcion: Int) -> Int { votos.values.filter { $0 == opcion }.count }

    /// Pregunta de 1 a 120 letras y de 2 a 4 opciones de 1 a 40, sin repetir.
    static func valida(pregunta: String, opciones: [String]) -> Bool {
        let p = pregunta.trimmingCharacters(in: .whitespacesAndNewlines)
        let o = opciones.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return !p.isEmpty && p.count <= 120 && o.count >= 2 && o.count <= 4 && !o.contains(where: { $0.count > 40 }) && Set(o.map { $0.lowercased() }).count == o.count
    }
}

/// Una fila del ranking de grupos. La escribe solo el servidor, cuando los dos grupos cargan el mismo resultado de un vs.
struct FilaRanking: Identifiable, Hashable {
    var id: String
    var nombre: String
    var zona: String
    var puntos: Int
    var jugados: Int = 0
    var ganados: Int = 0
    var empatados: Int = 0
    var perdidos: Int = 0
}

/// Lo que llega ya completado a la pantalla de crear partido.
struct BorradorCrear: Equatable {
    var fecha: Date
    var grupoId: String
}
