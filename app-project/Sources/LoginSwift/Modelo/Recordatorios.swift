import Foundation
#if !SKIP && os(iOS)
import UserNotifications
#endif

/// Un aviso que el teléfono muestra solo, a una hora fija, aunque la app esté cerrada.
struct Recordatorio: Hashable {
    var id: String
    var titulo: String
    var texto: String
    var fecha: Date
}

/// Qué recordatorios tocan y cómo se programan en cada teléfono.
/// No usan servidor: los agenda el propio teléfono cada vez que cambian mis partidos.
enum Recordatorios {
    /// El sistema de iPhone guarda hasta 64; con 30 alcanza y sobra.
    static let maximo = 30

    /// Qué cuesta bajarse antes y después de cada corte, para que nadie se entere tarde.
    static func textoVas(corte: Double, direccion: String) -> String {
        if corte == Partido.horasGratis {
            return "\(direccion). Confirmá tu lugar. Si no podés, bajate ahora gratis: en 15 minutos bajarse descuenta 3 de reputación."
        }
        if corte == Partido.horasPocoAviso {
            return "\(direccion). Confirmá tu lugar. Si no podés, bajate ahora (−3): en 15 minutos pasa a descontar 6."
        }
        return "\(direccion). Último aviso: bajarte ahora descuenta 6; en 15 minutos, 12. Y si no vas, 24."
    }

    /// Para cada partido donde juego u organizo:
    /// - "¿Vas?" antes de cada corte de 24, 12 y 4 horas (solo jugadores);
    /// - una hora antes de empezar.
    static func para(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> [Recordatorio] {
        var lista: [Recordatorio] = []
        // Un partido vs son dos partidos con la misma cancha y hora (uno por equipo): un solo aviso.
        var vistos = Set<String>()
        for partido in partidos where !partido.cancelado && partido.fecha > ahora {
            let organizo = partido.organizadorId == yo
            guard organizo || partido.aceptados[yo] != nil else { continue }
            let clave = "\(Int(partido.fecha.timeIntervalSince1970))|\(partido.direccion.lowercased())"
            if vistos.contains(clave) { continue }
            vistos.insert(clave)
            let hora = Fechas.hora(partido.fecha)
            // "¿Vas?": 15 minutos antes de cada corte (24, 12 y 4 h), cuando bajarse empieza a costar más.
            // Los dos primeros solo a quien no confirmó; el último, a todos los jugadores.
            if !organizo {
                let cortes: [Double] = [Partido.horasGratis, Partido.horasPocoAviso, Partido.horasAviso]
                for corte in cortes {
                    let cuando = partido.fecha.addingTimeInterval(-corte * 3600.0 - 15.0 * 60.0)
                    guard cuando > ahora else { continue }
                    if corte > Partido.horasAviso && partido.confirmados[yo] == true { continue }
                    lista.append(Recordatorio(
                        id: partido.id + "-vas-\(Int(corte))",
                        titulo: corte == Partido.horasGratis ? "¿Vas mañana a las \(hora)?" : "¿Seguís yendo a las \(hora)?",
                        texto: Recordatorios.textoVas(corte: corte, direccion: partido.direccion),
                        fecha: cuando
                    ))
                }
            }
            // 10 minutos antes: check-in. A quien organiza, mirar quién llegó.
            let diezMinutos = partido.fecha.addingTimeInterval(-600.0)
            if diezMinutos > ahora {
                lista.append(Recordatorio(
                    id: partido.id + "-llegada",
                    titulo: organizo ? "¿Llegaron todos?" : "¿Ya llegaste a la cancha?",
                    texto: organizo ? "Mirá quién hizo check-in en \(partido.direccion). Si falta alguien, escribile por el chat." : "Hacé check-in en \(partido.direccion): suma a tu reputación.",
                    fecha: diezMinutos
                ))
            }
            let unaHora = partido.fecha.addingTimeInterval(-3600.0)
            if unaHora > ahora {
                lista.append(Recordatorio(
                    id: partido.id + "-hora",
                    titulo: "En una hora: \(partido.direccion)",
                    texto: "\(partido.formato.nombre) a las \(hora). ¡Llevá agua!",
                    fecha: unaHora
                ))
            }
        }
        let ordenados = lista.sorted { $0.fecha < $1.fecha }
        return Array(ordenados.prefix(maximo))
    }

    /// Si viene en racha y esta semana todavía no tiene partido: un aviso el jueves a las 18 para no perderla.
    static func racha(_ e: Estadisticas, partidos: [Partido], yo: String, ahora: Date = Date()) -> Recordatorio? {
        guard e.racha >= 2, !e.jugoEstaSemana else { return nil }
        let semana = Estadisticas.semana(ahora)
        let tiene = partidos.contains { !$0.cancelado && $0.fecha > ahora && Estadisticas.semana($0.fecha) == semana && ($0.aceptados[yo] != nil || $0.organizadorId == yo) }
        guard !tiene else { return nil }
        // Lunes de esta semana a las 0 (Argentina) + 3 días y 18 horas = jueves 18 h.
        let lunes = Double(semana) * 7.0 * 86400.0 - 3.0 * 86400.0 + 3.0 * 3600.0
        let jueves = Date(timeIntervalSince1970: lunes + 3.0 * 86400.0 + 18.0 * 3600.0)
        guard jueves > ahora else { return nil }
        return Recordatorio(id: "racha-\(semana)", titulo: "🔥 \(e.racha) semanas seguidas", texto: "Esta semana todavía no jugaste. Buscá un partido y no pierdas la racha.", fecha: jueves)
    }

    /// Los partidos de la semana en mi zona: jueves a las 12, si esta semana todavía no tengo partido y hay alguno cerca.
    static func semana(cerca: Int, partidos: [Partido], yo: String, ahora: Date = Date()) -> Recordatorio? {
        guard cerca > 0 else { return nil }
        let semana = Estadisticas.semana(ahora)
        let tiene = partidos.contains { !$0.cancelado && $0.fecha > ahora && Estadisticas.semana($0.fecha) == semana && ($0.aceptados[yo] != nil || $0.organizadorId == yo) }
        guard !tiene else { return nil }
        let lunes = Double(semana) * 7.0 * 86400.0 - 3.0 * 86400.0 + 3.0 * 3600.0
        let jueves = Date(timeIntervalSince1970: lunes + 3.0 * 86400.0 + 12.0 * 3600.0)
        guard jueves > ahora else { return nil }
        let texto = cerca == 1 ? "Hay 1 partido cerca tuyo que busca gente. ¿Te sumás?" : "Hay \(cerca) partidos cerca tuyo que buscan gente. ¿Te sumás?"
        return Recordatorio(id: "semana-\(semana)", titulo: "⚽ ¿Jugás esta semana?", texto: texto, fecha: jueves)
    }

    /// La persona los puede apagar en Configurar perfil. Arrancan prendidos.
    static var activados: Bool {
        get { !UserDefaults.standard.bool(forKey: "one_sin_recordatorios") }
        set { UserDefaults.standard.set(!newValue, forKey: "one_sin_recordatorios") }
    }

    /// Borra los que había y agenda estos. Pide permiso la primera vez que hay algo para avisar.
    @MainActor static func programar(_ lista: [Recordatorio]) async {
        let quedan = activados ? lista : [Recordatorio]()
        #if SKIP
        // La versión de Android está en Skip/RecordatoriosAndroid.kt.
        cancelarRecordatoriosAndroid()
        if quedan.isEmpty { return }
        guard await PermisoAvisos.pedir() else { return }
        for recordatorio in quedan {
            programarRecordatorioAndroid(recordatorio.id, recordatorio.titulo, recordatorio.texto, recordatorio.fecha.timeIntervalSince1970)
        }
        #elseif os(iOS)
        let centro = UNUserNotificationCenter.current()
        centro.removeAllPendingNotificationRequests()
        if quedan.isEmpty { return }
        // La primera vez muestra el cartel del sistema; después responde solo.
        guard (try? await centro.requestAuthorization(options: [.alert, .sound])) == true else { return }
        for recordatorio in quedan {
            let contenido = UNMutableNotificationContent()
            contenido.title = recordatorio.titulo
            contenido.body = recordatorio.texto
            contenido.sound = .default
            let segundos = max(1.0, recordatorio.fecha.timeIntervalSinceNow)
            let cuando = UNTimeIntervalNotificationTrigger(timeInterval: segundos, repeats: false)
            try? await centro.add(UNNotificationRequest(identifier: recordatorio.id, content: contenido, trigger: cuando))
        }
        #endif
    }
}
