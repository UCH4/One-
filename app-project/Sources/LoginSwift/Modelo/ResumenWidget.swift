import Foundation

/// Lo que muestra el widget de la pantalla de inicio (spec 017/018). Cambia según el momento:
/// 1. "partido": mi próximo partido (cuenta regresiva si es dentro de 24 h, cupos, clima).
/// 2. "despues": terminó hace poco un partido mío → "¿Cómo salió?" (votar figura).
/// 3. "votacion": hay una votación de mi grupo abierta en la que no voté.
/// 4. "cerca": no tengo partido, pero hay partidos cerca que buscan gente.
/// 5. "nada".
struct ResumenWidget: Equatable {
    var modo: String = "partido"
    var id: String
    var fecha: Date
    var cancha: String
    var libres: Int
    /// Lugares en total (para la barra o los puntitos).
    var total: Int = 0
    /// "Falta arquero", "Faltan 3 jugadores" o "Equipo completo".
    var falta: String = ""
    /// "24° · 30 % de lluvia", si ya se trajo el pronóstico.
    var clima: String = ""
    /// Organizo yo (muestra el botón "Pedir refuerzo" cuando falta poco).
    var esMio: Bool = false
    /// Para "votacion" y "cerca": textos ya armados.
    var cabecera: String = ""
    var grande: String = ""
    var detalle: String = ""
    /// Votación: hasta 2 opciones "Jue 21:00" con sus votos.
    var opciones: [String] = []
    var votos: [Int] = []

    /// Se sigue mostrando hasta 2 horas después de empezar ("Jugando ahora").
    static let horasJugando: Double = 2.0
    /// "¿Cómo salió?" se muestra hasta 12 horas después de terminar.
    static let horasDespues: Double = 12.0

    /// El próximo partido no cancelado que organizo o en el que me aceptaron.
    static func elegir(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> Partido? {
        let desde = ahora.addingTimeInterval(-horasJugando * 3600.0)
        let mios = partidos.filter { p in
            !p.cancelado && p.fecha > desde && (p.organizadorId == yo || p.aceptados[yo] != nil)
        }
        return mios.sorted { $0.fecha < $1.fecha }.first
    }

    /// Un partido mío que terminó hace menos de 12 horas.
    static func recienJugado(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> Partido? {
        let fin = horasJugando * 3600.0
        let mios = partidos.filter { p in
            let paso = ahora.timeIntervalSince(p.fecha)
            return !p.cancelado && paso > fin && paso < fin + horasDespues * 3600.0
                && (p.organizadorId == yo || p.aceptados[yo] != nil)
        }
        return mios.sorted { $0.fecha > $1.fecha }.first
    }

    static func textoClima(_ c: Clima?) -> String {
        guard let c else { return "" }
        let grados = Int(c.temperatura.rounded())
        return c.lluvia >= 20 ? "\(grados)° · \(c.lluvia) % de lluvia" : "\(grados)° · sin lluvia"
    }

    /// Qué mostrar ahora. El próximo partido manda si es dentro de 24 h; si no, primero lo recién jugado,
    /// después una votación sin votar, después el partido de dentro de unos días, y por último los de cerca.
    /// `muestra`: "auto", "racha" o "cerca" (lo elige el usuario en Configurar). El partido dentro de 24 h siempre gana.
    static func decidir(proximo: ResumenWidget?, despues: ResumenWidget?, votacion: ResumenWidget?, cerca: ResumenWidget?, racha: ResumenWidget? = nil, muestra: String = "auto", ahora: Date = Date()) -> ResumenWidget? {
        if let p = proximo, p.fecha.timeIntervalSince(ahora) < 24.0 * 3600.0 { return p }
        if muestra == "racha" { return racha }
        if muestra == "cerca" { return cerca ?? racha }
        if let d = despues { return d }
        if let v = votacion { return v }
        if let p = proximo { return p }
        return cerca ?? racha
    }

    /// Mi racha de semanas seguidas jugando.
    static func racha(_ e: Estadisticas, ahora: Date = Date()) -> ResumenWidget {
        var r = ResumenWidget(modo: "racha", id: "racha", fecha: ahora, cancha: "", libres: 0)
        r.cabecera = "🔥 Tu racha"
        if e.racha == 0 {
            r.grande = "Arrancá tu racha"
            r.detalle = "Jugá esta semana y empezá a sumar"
        } else {
            r.grande = e.racha == 1 ? "1 semana" : "\(e.racha) semanas"
            r.detalle = e.jugoEstaSemana ? "Ya jugaste esta semana ✅" : "Esta semana todavía no jugaste"
        }
        r.falta = "Mejor: \(e.mejorRacha) · \(e.jugados) " + (e.jugados == 1 ? "partido" : "partidos")
        r.esMio = !e.jugoEstaSemana
        return r
    }

    /// Resumen de los partidos cerca que buscan gente (en las próximas 24 h). nil si no hay.
    static func cerca(_ partidos: [(partido: Partido, km: Double, libres: Int)], ahora: Date = Date()) -> ResumenWidget? {
        let sirven = partidos.filter { $0.libres > 0 && $0.partido.fecha > ahora && $0.partido.fecha < ahora.addingTimeInterval(24.0 * 3600.0) && !$0.partido.cancelado }
        guard let mejor = sirven.min(by: { $0.km < $1.km }) else { return nil }
        let km = mejor.km < 10.0 ? String(format: "%.1f", mejor.km).replacingOccurrences(of: ".", with: ",") : "\(Int(mejor.km))"
        var r = ResumenWidget(modo: "cerca", id: mejor.partido.id, fecha: mejor.partido.fecha, cancha: mejor.partido.direccion, libres: mejor.libres)
        r.cabecera = "📍 Cerca tuyo hoy"
        r.grande = "\(sirven.count)"
        r.detalle = sirven.count == 1 ? "partido busca jugadores" : "partidos buscan jugadores"
        r.falta = "El más cerca: \(km) km · " + (mejor.libres == 1 ? "falta 1" : "faltan \(mejor.libres)")
        return r
    }

    /// La primera votación abierta de mis grupos en la que todavía no voté.
    static func votacion(_ encuestas: [(grupoId: String, grupo: String, encuesta: Encuesta)], yo: String, ahora: Date = Date()) -> ResumenWidget? {
        guard let v = encuestas.first(where: { $0.encuesta.abierta(ahora: ahora) && $0.encuesta.votos[yo] == nil }) else { return nil }
        let e = v.encuesta
        var r = ResumenWidget(modo: "votacion", id: v.grupoId, fecha: e.fecha, cancha: "", libres: 0)
        r.cabecera = "🗳️ \(v.grupo) · votación"
        r.grande = e.pregunta
        let orden = Array(0..<e.opciones.count).sorted { e.cuantos($0) > e.cuantos($1) }
        r.opciones = orden.prefix(2).map { e.opciones[$0] }
        r.votos = orden.prefix(2).map { e.cuantos($0) }
        return r
    }
}
