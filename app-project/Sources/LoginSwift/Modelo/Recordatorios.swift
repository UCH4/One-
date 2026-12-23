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

    /// Para cada partido donde juego u organizo:
    /// - un poco antes del límite de 3 horas, para bajarse sin que cuente como baja tarde (solo jugadores);
    /// - una hora antes de empezar.
    static func para(_ partidos: [Partido], yo: String, ahora: Date = Date()) -> [Recordatorio] {
        var lista: [Recordatorio] = []
        for partido in partidos where !partido.cancelado && partido.fecha > ahora {
            let organizo = partido.organizadorId == yo
            guard organizo || partido.aceptados[yo] != nil else { continue }
            let hora = Fechas.hora(partido.fecha)
            // "¿Venís?": un día antes, a quien todavía no confirmó.
            if !organizo && partido.confirmados[yo] != true {
                let unDia = partido.fecha.addingTimeInterval(-24.0 * 3600.0)
                if unDia > ahora {
                    lista.append(Recordatorio(
                        id: partido.id + "-venis",
                        titulo: "¿Venís mañana a las \(hora)?",
                        texto: "\(partido.direccion). Entrá y confirmá tu lugar, así el organizador sabe con quién cuenta.",
                        fecha: unDia
                    ))
                }
            }
            if !organizo {
                let limite = partido.fecha.addingTimeInterval(-Partido.horasAviso * 3600.0)
                let aviso = limite.addingTimeInterval(-30.0 * 60.0)
                if aviso > ahora {
                    lista.append(Recordatorio(
                        id: partido.id + "-limite",
                        titulo: "Hoy jugás a las \(hora)",
                        texto: "\(partido.direccion). Si no podés ir, bajate antes de las \(Fechas.hora(limite)): después cuenta como baja tarde.",
                        fecha: aviso
                    ))
                }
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
