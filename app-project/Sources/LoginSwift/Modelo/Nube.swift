import Foundation
#if SKIP
// Firebase para Android, traducido por Skip.
import SkipFirebaseCore
import SkipFirebaseAuth
import SkipFirebaseFirestore
// Notificaciones push: por ahora solo en Android (en iPhone hace falta la cuenta paga de Apple).
import SkipFirebaseMessaging
#else
// Firebase para iPhone.
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
#endif

/// Algo que cambió en Firebase y hay que mostrar.
enum Novedad {
    // Cada caso lleva adentro los datos nuevos.
    case partidos([Partido])
    // Partidos donde participo, de cualquier fecha: "organizo" o "juego". Así no se pierden sus chats.
    case propios(String, [Partido])
    case misPedidos([Solicitud])
    case pedidosRecibidos([Solicitud])
    case mensajes(String, [Mensaje])
    case jugador(Jugador)
    case torneos([Torneo])
    // Id del torneo y sus equipos o inscriptos.
    case equipos(String, [Equipo])
    case inscriptos(String, [Inscripto])
    // Gente que me agregó de amigo con mi código.
    case meAgregaron([Persona])
    // Invitaciones a equipos de torneo: id del torneo, true si son las que recibí, y la lista.
    case invitaciones(String, Bool, [Invitacion])
    // Resultados que cargaron los capitanes de un torneo.
    case resultadosCapitanes(String, [ResultadoCapitan])
    // Mensajes del chat de un torneo.
    case mensajesTorneo(String, [Mensaje])
    // Chat privado con un amigo: id del amigo y mensajes.
    case mensajesAmigo(String, [Mensaje])
    // Mis grupos fijos, y el chat de uno mientras está abierto.
    case grupos([Grupo])
    // Grupos a los que me invitaron y todavía no acepté.
    case gruposInvitado([Grupo])
    case mensajesGrupo(String, [Mensaje])
    case encuestas(String, [Encuesta])
    // Ideas y quejas de los testers.
    case ideas([Idea])
    // Gente sin la app que se anotó por el link en mis partidos.
    case anotadosWeb([AnotadoWeb])
    // Canchas patrocinadas vigentes.
    case patrocinios([Patrocinio])
    case problema(String)
    // true si los datos están al día con el servidor, false si son los guardados en el teléfono.
    case conexion(Bool)
}

/// Algo que hizo el usuario y hay que guardar.
enum Cambio {
    case perfil(Perfil)
    case partido(Partido)
    case cancelacion(String)
    case pedido(Solicitud)
    case baja(Solicitud)
    // Baja entre 3 y 2 horas antes: va junto con la falta.
    case bajaTarde(Solicitud, Falta)
    // El organizador saca a un aceptado (más de 3 horas antes).
    case sacar(Solicitud)
    // El organizador cambia fecha, cancha, cupos, precio o nota.
    case edicion(Partido)
    // El organizador marca o desmarca que alguien no fue.
    case falta(Falta)
    case bajaFalta(Falta)
    case respuesta(Solicitud)
    case mensaje(Mensaje)
    // Torneo nuevo, o cambios del organizador (fixture, resultados, estado).
    case torneo(Torneo)
    // Anotar un equipo: se guarda junto con su capitán como primer jugador.
    case equipo(Equipo, Inscripto)
    case bajaEquipo(Equipo)
    // Anotarse, cambiar de equipo o salir.
    case inscripto(Inscripto)
    case bajaInscripto(Inscripto)
    // Reportar a alguien.
    case reporte(Reporte)
    // Aviso de que agregué a alguien de amigo, para que me agregue también: mi nombre e id del otro.
    case amistad(String, String)
    // Ya me sumó de amigo: se borra el aviso (de quién venía).
    case amistadVista(String)
    // Invitación de un capitán a un jugador sin equipo, y su respuesta (se borra).
    case invitacion(Invitacion)
    // Un capitán carga el resultado de su partido de torneo.
    case resultadoCapitan(ResultadoCapitan)
    case bajaInvitacion(Invitacion)
    case mensajeTorneo(String, Mensaje)
    // Mensaje privado a un amigo: id del amigo.
    case mensajeAmigo(String, Mensaje)
    // "¿Venís?": confirmo que voy al partido (id).
    case confirmo(String)
    // Check-in: llegué a la cancha (id del partido).
    case llegue(String)
    // Quien organiza marca quién pagó y arma los equipos parejos (id del partido y el mapa completo).
    case pagos(String, [String: Bool])
    case equipos(String, [String: Int])
    // Grupos fijos: crear o cambiar (quien lo creó), borrar, salirme y escribir en su chat.
    case grupo(Grupo)
    case bajaGrupo(String)
    case salirGrupo(String)
    // Quién ve un partido privado o de grupo, sin avisarle a nadie.
    case visibles(String, [String])
    // Quien lo creó invita, saca una invitación o saca a alguien.
    case invitarGrupo(String, Persona)
    case desinvitarGrupo(String, String)
    case sacarDeGrupo(String, String)
    // El invitado acepta (con su nombre) o rechaza.
    case aceptarGrupo(String, String)
    case rechazarGrupo(String)
    case mensajeGrupo(String, Mensaje)
    /// Reaccionar a un mensaje: tipo de chat (partido, torneo, amigo, grupo), id del chat, id del mensaje y emoji (vacío para sacarla).
    case reaccion(String, String, String, String)
    case encuesta(Encuesta)
    case votar(String, String, Int)
    // Mi voto a la figura de un partido.
    case figura(Voto)
    /// Lo que le puse a un compañero al terminar el partido.
    case calificacion(Calificacion)
    // Un amigo reservado o invitado se suma solo: su pedido ya aceptado y su lugar, juntos.
    case meSumo(Solicitud)
    // Vincular mi partido con el de otro organizador para jugar "vs" (id del mío, id del rival, nombre de mi equipo).
    case vinculo(String, String, String)
    // Resultado de un partido (lo carga quien organiza) y la validación de un jugador (id del partido).
    case resultado(Resultado)
    case validacion(String, Validacion)
    case idea(Idea)
    case bajaIdea(String)
    // Sumar o sacar mi voto a una idea: id y si lo sumo.
    case voto(String, Bool)
    /// "Ya le pagué": no se guarda nada, solo le avisa a quien organiza.
    case yaPague(String)
    /// Problema reportado desde Configurar.
    case problema(Problema)
    /// "Falta gente": quien organiza pide que les avisen a los jugadores de la zona (id del partido).
    /// No se guarda nada: el servidor comprueba, avisa una sola vez y lo anota en el partido.
    /// El partido y lo que se le paga a cada reemplazo (0 si no paga).
    case urgente(String, Int)
    /// Quien organiza cambia los lugares guardados: id del partido, todos los guardados y el puesto que se liberó ("" si ninguno).
    case guardados(String, [String: String], String)
    /// Respuesta a alguien que se anotó por el link: con los guardados nuevos si se acepta, nil si no.
    case anotadoWeb(AnotadoWeb, [String: String]?)
    /// Quien organiza corta el partido fijo: no se arma más solo cada semana (id del partido).
    case cortarFijo(String)
}

/// Lee y escribe en Firestore. Quién puede hacer qué lo deciden las reglas de `firestore.rules`.
@MainActor final class Nube {
    // Código de la cuenta abierta.
    let uid: String
    // Conexiones abiertas con Firestore, para poder cerrarlas después.
    private var escuchas: [ListenerRegistration] = []
    // Una conexión por chat: id del partido -> conexión.
    private var chats: [String: ListenerRegistration] = [:]
    // Chats que hay que seguir.
    private var misChats: [String] = []
    // Cuántas veces se reintentó cada chat.
    private var intentos: [String: Int] = [:]
    // Escuchas de equipos e inscriptos del torneo abierto: id del torneo -> conexiones.
    private var torneoAbierto: [String: [ListenerRegistration]] = [:]
    // Función a la que se le avisan las novedades. La pone la Tienda.
    private var avisar: (Novedad) -> Void = { _ in }

    init(uid: String) {
        self.uid = uid
    }

    /// Falso si falta el archivo de configuración de Firebase: la app usa datos de prueba.
    nonisolated static var disponible: Bool { FirebaseApp.app() != nil }

    nonisolated static func configurar() {
        #if SKIP
        // Android lee google-services.json al arrancar.
        // App Check: Google confirma que el pedido viene de la app original bajada de Play, no de un robot o una copia.
        // Mientras no se exija en la consola, si falla no pasa nada.
        com.google.firebase.appcheck.FirebaseAppCheck.getInstance().installAppCheckProviderFactory(
            com.google.firebase.appcheck.playintegrity.PlayIntegrityAppCheckProviderFactory.getInstance())
        #else
        // Sin este archivo no hay Firebase.
        guard Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil else { return }
        // Conecta la app con tu proyecto.
        FirebaseApp.configure()
        #endif
    }

    // Entrada a la base de datos.
    private var base: Firestore { Firestore.firestore() }
    // Una colección es como una carpeta de documentos. Hay una por tipo de dato.
    private var perfiles: CollectionReference { base.collection("one_perfiles") }
    // Amigos y bloqueados: un documento por persona que solo lee ella.
    private var privados: CollectionReference { base.collection("one_privados") }
    // Reportes: se escriben desde la app y se leen solo desde la consola de Firebase.
    private var reportes: CollectionReference { base.collection("one_reportes") }
    // Avisos de amistad: "de" agregó a "para".
    private var amistades: CollectionReference { base.collection("one_amistades") }
    private var ideas: CollectionReference { base.collection("one_ideas") }
    // Bajas tarde y "no vino": de acá sale la reputación.
    private var faltas: CollectionReference { base.collection("one_faltas") }
    // Token de notificaciones de cada teléfono de la persona.
    private var tokens: CollectionReference { base.collection("one_tokens") }
    // Grupos fijos y votos a la figura.
    private var grupos: CollectionReference { base.collection("one_grupos") }
    private var votos: CollectionReference { base.collection("one_votos") }
    private var calificaciones: CollectionReference { base.collection("one_calificaciones") }
    /// Los promedios de cada jugador: los arma el servidor de avisos.
    private var notas: CollectionReference { base.collection("one_notas") }
    // Resultados de los partidos jugados, con las validaciones de los que fueron.
    private var resultados: CollectionReference { base.collection("one_resultados") }
    // Problemas reportados desde la app: se leen solo desde la consola de Firebase.
    private var problemas: CollectionReference { base.collection("one_problemas") }
    // Gente sin la app que se anotó desde el link de un partido. Los escribe el servidor de avisos.
    private var anotadosWeb: CollectionReference { base.collection("one_anotados_web") }

    /// El resultado de un partido y sus validaciones (nil si todavía no se cargó).
    /// Los 50 grupos con más puntos.
    // MARK: Administración

    /// Si esta cuenta administra la app (tiene su documento en one_admins).
    func soyAdmin() async -> Bool {
        guard let uid = Auth.auth().currentUser?.uid, let doc = try? await base.collection("one_admins").document(uid).getDocument() else { return false }
        return doc.exists
    }

    /// Las últimas cuentas creadas o cambiadas (hasta 300).
    func traerPerfiles() async throws -> [Perfil] {
        let lista = try await perfiles.limit(to: 300).getDocuments()
        return lista.documents.compactMap { Fichas.perfil($0.documentID, $0.data()) }
    }

    func traerSospechas() async throws -> [Sospecha] {
        let lista = try await base.collection("one_sospechas").getDocuments()
        return lista.documents.map { d in
            let datos = d.data()
            let fecha = (datos["fecha"] as? Double) ?? Double((datos["fecha"] as? Int64) ?? 0)
            return Sospecha(id: d.documentID, motivo: datos["motivo"] as? String ?? "", fecha: Date(timeIntervalSince1970: fecha))
        }
    }

    func marcarSospecha(_ uid: String, motivo: String, marcar: Bool) async throws {
        let doc = base.collection("one_sospechas").document(uid)
        if marcar {
            try await doc.setData(["motivo": String(motivo.prefix(200)), "fecha": Date().timeIntervalSince1970])
        } else {
            try await doc.delete()
        }
    }

    func traerRankingGrupos() async throws -> [FilaRanking] {
        let lista = try await base.collection("one_ranking").order(by: "puntos", descending: true).limit(to: 50).getDocuments()
        return lista.documents.compactMap { Fichas.filaRanking($0.documentID, $0.data()) }
    }

    func traerResultado(_ partidoId: String) async throws -> ResultadoCargado? {
        let documento = try await resultados.document(partidoId).getDocument()
        guard let datos = documento.data(), let resultado = Fichas.resultado(partidoId, datos) else { return nil }
        let lista = try await resultados.document(partidoId).collection("validaciones").getDocuments()
        var validaciones: [Validacion] = []
        for d in lista.documents {
            let v = d.data()
            if let deAcuerdo = v["deAcuerdo"] as? Bool {
                validaciones.append(Validacion(jugadorId: d.documentID, deAcuerdo: deAcuerdo, version: Int(Fichas.numeroPublico(v["version"]) ?? 0.0)))
            }
        }
        return ResultadoCargado(resultado: resultado, validaciones: validaciones)
    }

    /// Dirección del servidor de avisos (servidor-avisos/, en Cloudflare). Vacía: no se avisa.
    static let servidorAvisos = "https://one-avisos.almacena-gemini.workers.dev/avisar"

    // MARK: Notificaciones

    // El token de este teléfono, para sacarlo al cerrar sesión.
    private var miToken: String? = nil

    /// Pide permiso y guarda el token de este teléfono, para que el servidor le pueda mandar avisos.
    func registrarNotificaciones() async {
        #if SKIP
        crearCanalesAndroid()
        guard !Nube.servidorAvisos.isEmpty, await PermisoAvisos.pedir() else { return }
        do {
            let token = try await Messaging.messaging().token()
            miToken = token
            try await tokens.document(uid).setData(["tokens": FieldValue.arrayUnion([token])], merge: true)
        } catch {
            logger.error("No se pudo registrar el teléfono para avisos: \(error)")
        }
        #endif
    }

    /// Al cerrar sesión, este teléfono deja de recibir los avisos de esta cuenta.
    func olvidarTelefono() async {
        guard let miToken else { return }
        try? await tokens.document(uid).updateData(["tokens": FieldValue.arrayRemove([miToken])])
    }

    /// "Falta uno cerca": anota este teléfono en los temas de su zona y lo saca de los que ya no van.
    /// Se vuelve a anotar en todos cada vez, por si la vez anterior no había internet.
    func anotarCerca(_ nuevos: [String], antes: [String]) async {
        #if SKIP
        for tema in antes {
            if !nuevos.contains(tema) { try? await Messaging.messaging().unsubscribe(fromTopic: tema) }
        }
        for tema in nuevos {
            try? await Messaging.messaging().subscribe(toTopic: tema)
        }
        #endif
    }

    /// Quien creó la encuesta la cierra.
    func cerrarEncuesta(_ grupoId: String, _ encuestaId: String) async {
        do {
            try await grupos.document(grupoId).collection("encuestas").document(encuestaId).updateData(["cerrada": true])
            // Le avisa al grupo qué ganó.
            await avisarEvento(["tipo": "encuestaCerrada", "grupoId": grupoId, "encuestaId": encuestaId])
        } catch { logger.error("No se pudo cerrar la encuesta: \(error)") }
    }

    // MARK: Fotos del partido

    /// Las fichas de las fotos (solo las ven los que jugaron).
    func traerFotos(_ partidoId: String) async -> [FotoPartido] {
        guard let lista = try? await partidos.document(partidoId).collection("fotos").limit(to: 60).getDocuments() else { return [] }
        return lista.documents.compactMap { d in
            let datos = d.data()
            guard let autorId = datos["autorId"] as? String, let fecha = Fichas.numeroPublico(datos["fecha"]) else { return nil }
            let reportes: [String] = (datos["reportes"] as? [Any] ?? []).compactMap { $0 as? String }
            return FotoPartido(id: d.documentID, autorId: autorId, autorNombre: datos["autorNombre"] as? String ?? "", fecha: Date(timeIntervalSince1970: fecha), reportes: reportes)
        }.sorted { $0.fecha < $1.fecha }
    }

    /// Sube (con datos) o borra (con fotoId) una foto del partido. nil si salió bien, o el motivo.
    func fotoPartido(_ partidoId: String, datos: Data?, borrar fotoId: String = "") async -> String? {
        let camino = datos == nil && !fotoId.isEmpty ? "\(partidoId)/\(fotoId)" : partidoId
        guard let url = URL(string: "https://uchalabs.pages.dev/foto-partido/\(camino)"), let usuario = Auth.auth().currentUser else { return "Tenés que entrar con tu cuenta." }
        do {
            let token = try await usuario.getIDToken()
            var pedido = URLRequest(url: url)
            pedido.httpMethod = datos == nil ? "DELETE" : "POST"
            pedido.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
            if let datos {
                pedido.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
                pedido.httpBody = datos
            }
            let (cuerpo, respuesta) = try await URLSession.shared.data(for: pedido)
            if (respuesta as? HTTPURLResponse)?.statusCode == 200 { return nil }
            let json = try? JSONSerialization.jsonObject(with: cuerpo) as? [String: Any]
            return (json?["error"] as? String) ?? "No se pudo. Probá de nuevo."
        } catch {
            logger.error("Falló la foto del partido: \(error)")
            return "Revisá tu conexión y probá de nuevo."
        }
    }

    /// Reporto una foto: me sumo a sus reportes.
    func reportarFoto(_ partidoId: String, fotoId: String) async {
        do { try await partidos.document(partidoId).collection("fotos").document(fotoId).updateData(["reportes": FieldValue.arrayUnion([uid])]) } catch { logger.error("No se pudo reportar: \(error)") }
    }

    // MARK: Feed de amigos

    private var actividades: CollectionReference { base.collection("one_actividad") }

    /// Cuento algo mío a mis amigos. De paso borro lo mío de hace más de 2 semanas.
    func publicarActividad(_ a: Actividad, para: [String]) async {
        let datos: [String: Any] = ["autorId": uid, "autorNombre": a.autorNombre, "tipo": a.tipo, "texto": a.texto,
                                    "partidoId": a.partidoId, "fecha": a.fecha.timeIntervalSince1970, "para": Array(para.prefix(300)), "reacciones": [String: Any]()]
        do { try await actividades.document(a.id).setData(datos) } catch { logger.error("No se pudo publicar la actividad: \(error)") }
        let viejo = Date().addingTimeInterval(-Actividad.dias * 86400.0).timeIntervalSince1970
        if let mias = try? await actividades.whereField("autorId", isEqualTo: uid).limit(to: 60).getDocuments() {
            for d in mias.documents where (Fichas.numeroPublico(d.data()["fecha"]) ?? 0.0) < viejo {
                try? await actividades.document(d.documentID).delete()
            }
        }
    }

    /// Lo que mis amigos me cuentan.
    func traerFeed() async -> [Actividad] {
        guard let lista = try? await actividades.whereField("para", arrayContains: uid).limit(to: 120).getDocuments() else { return [] }
        return lista.documents.compactMap { Fichas.actividad($0.documentID, $0.data()) }
    }

    /// Reacciono (o saco mi reacción con nil).
    func reaccionarActividad(_ id: String, emoji: String?) async {
        let valor: Any = emoji ?? FieldValue.delete()
        do { try await actividades.document(id).updateData(["reacciones.\(uid)": valor]) } catch { logger.error("No se pudo reaccionar: \(error)") }
    }

    /// Borro todo lo mío (por ejemplo, si apago "Mostrar mi actividad").
    func borrarMiActividad() async {
        if let mias = try? await actividades.whereField("autorId", isEqualTo: uid).limit(to: 100).getDocuments() {
            for d in mias.documents { try? await actividades.document(d.documentID).delete() }
        }
    }

    // MARK: Buscar jugadores

    private var disponibles: CollectionReference { base.collection("one_disponibles") }

    /// Aparezco en "Buscar jugadores": solo mi casilla aproximada y mis puestos (nunca la ubicación exacta).
    func publicarDisponible(celda: String, puestos: [String]) async {
        let datos: [String: Any] = ["celda": celda, "puestos": Array(puestos.prefix(3)), "desde": Date().timeIntervalSince1970]
        do { try await disponibles.document(uid).setData(datos) } catch { logger.error("No se pudo aparecer en la búsqueda: \(error)") }
    }

    /// Dejo de aparecer.
    func quitarDisponible() async {
        do { try await disponibles.document(uid).delete() } catch { logger.error("No se pudo dejar de aparecer: \(error)") }
    }

    /// Los que aparecen en estas casillas: id -> puestos.
    func buscarDisponibles(celdas: [String]) async -> [String: [String]] {
        var lista: [Any] = []
        for celda in celdas.prefix(10) { lista.append(celda) }
        guard let encontrados = try? await disponibles.whereField("celda", in: lista).limit(to: 100).getDocuments() else { return [:] }
        var resultado: [String: [String]] = [:]
        for documento in encontrados.documents {
            let puestos: [String] = (documento.data()["puestos"] as? [Any] ?? []).compactMap { $0 as? String }
            resultado[documento.documentID] = puestos
        }
        return resultado
    }

    /// Perfiles por id, de a 30 (el máximo que acepta Firestore por consulta).
    func traerPerfiles(ids: [String]) async -> [Perfil] {
        var lista: [Perfil] = []
        var desde = 0
        while desde < ids.count {
            var tanda: [Any] = []
            var i = desde
            while i < ids.count && i < desde + 30 {
                tanda.append(ids[i])
                i += 1
            }
            desde = i
            if let encontrados = try? await perfiles.whereField(FieldPath.documentID(), in: tanda).getDocuments() {
                for documento in encontrados.documents {
                    if let perfil = Fichas.perfil(documento.documentID, documento.data()) { lista.append(perfil) }
                }
            }
        }
        return lista
    }

    /// Invita a un jugador: lo anota como invitado y suma 1 a su contador del día, todo junto.
    /// Nadie puede leer el contador, así que prueba con 1, 2 y 3: entra el que corresponde.
    func invitarCerca(partidoId: String, jugadorId: String, puesto: String) async -> Bool {
        let dia = Int(Date().timeIntervalSince1970 / 86400.0)
        for cuenta in 1...Disponibles.porDia {
            let lote = base.batch()
            lote.updateData(["invitados.\(jugadorId)": puesto, "ultimoInvitado": jugadorId], forDocument: partidos.document(partidoId))
            let limite: [String: Any] = ["cuenta": cuenta, "partidoId": partidoId, "jugadorId": jugadorId]
            lote.setData(limite, forDocument: base.collection("one_limite_invitaciones").document("\(jugadorId)_\(dia)"))
            do {
                try await lote.commit()
                await avisarEvento(["tipo": "invitacionCerca", "partidoId": partidoId, "jugadorId": jugadorId])
                return true
            } catch {
                logger.error("Invitación \(cuenta) rechazada: \(error)")
            }
        }
        return false
    }

    /// Le pide al servidor que avise a los demás de lo que acabo de hacer. Si falla, no pasa nada grave.
    /// Qué le cuenta al servidor cada cambio. Puede ser más de una cosa (sacar a alguien también libera su lugar).
    static func eventos(_ cambio: Cambio, uid: String) -> [[String: String]] {
        switch cambio {
        case .pedido(let s): return [["tipo": "pedido", "solicitudId": s.id]]
        case .respuesta(let s): return [["tipo": "respuesta", "solicitudId": s.id]]
        // Se libera un lugar: el servidor hace entrar al primero de la lista de espera, si el partido lo permite.
        case .sacar(let s): return [["tipo": "sacar", "solicitudId": s.id], ["tipo": "lugarLibre", "partidoId": s.partidoId, "posicion": s.posicion.rawValue]]
        case .baja(let s): return s.estado == .aceptada ? [["tipo": "lugarLibre", "partidoId": s.partidoId, "posicion": s.posicion.rawValue]] : []
        case .bajaTarde(let s, _): return [["tipo": "lugarLibre", "partidoId": s.partidoId, "posicion": s.posicion.rawValue]]
        case .mensaje(let m): return [["tipo": "mensaje", "partidoId": m.partidoId, "mensajeId": m.id]]
        case .edicion(let p): return [["tipo": "edicion", "partidoId": p.id]]
        case .cancelacion(let id): return [["tipo": "cancelacion", "partidoId": id]]
        // Si es un vs entre grupos y el rival cargó lo mismo, el servidor suma al ranking.
        case .resultado(let r): return [["tipo": "resultadoVs", "partidoId": r.partidoId]]
        case .invitacion(let i): return [["tipo": "invitacion", "torneoId": i.torneoId, "invitacionId": i.id]]
        case .mensajeTorneo(let torneoId, let m): return [["tipo": "mensajeTorneo", "torneoId": torneoId, "mensajeId": m.id]]
        case .mensajeAmigo(let amigoId, let m): return [["tipo": "mensajeAmigo", "charlaId": Nube.charla(uid, amigoId), "mensajeId": m.id]]
        case .mensajeGrupo(let grupoId, let m): return [["tipo": "mensajeGrupo", "grupoId": grupoId, "mensajeId": m.id]]
        case .vinculo(let partidoId, let rivalId, _): return [["tipo": "desafio", "partidoId": partidoId, "rivalId": rivalId]]
        // Partido nuevo: les avisa a mis amigos.
        case .partido(let p): return [["tipo": "partidoNuevo", "partidoId": p.id]]
        case .yaPague(let partidoId): return [["tipo": "yaPague", "partidoId": partidoId]]
        case .urgente(let partidoId, let pago): return [["tipo": "urgente", "partidoId": partidoId, "pago": "\(pago)"]]
        // Si se liberó un lugar guardado, puede entrar el primero de la lista de espera.
        case .guardados(let partidoId, _, let liberado): return liberado.isEmpty ? [] : [["tipo": "lugarLibre", "partidoId": partidoId, "posicion": liberado]]
        default: return []
        }
    }

    /// Sube mi foto de perfil (JPEG chico). Devuelve nil si quedó, o el motivo si no (por ejemplo, la IA la rechazó).
    func subirFoto(_ datos: Data) async -> String? {
        return await pedirFoto(metodo: "POST", datos: datos)
    }

    /// Borra mi foto de perfil. nil si salió bien.
    func borrarFoto() async -> String? {
        return await pedirFoto(metodo: "DELETE", datos: nil)
    }

    private func pedirFoto(metodo: String, datos: Data?) async -> String? {
        guard let url = URL(string: Fotos.servidor), let usuario = Auth.auth().currentUser else { return "Tenés que entrar con tu cuenta." }
        do {
            let token = try await usuario.getIDToken()
            var pedido = URLRequest(url: url)
            pedido.httpMethod = metodo
            pedido.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
            if let datos {
                pedido.setValue("image/jpeg", forHTTPHeaderField: "Content-Type")
                pedido.httpBody = datos
            }
            let (cuerpo, respuesta) = try await URLSession.shared.data(for: pedido)
            let estado = (respuesta as? HTTPURLResponse)?.statusCode ?? 0
            if estado == 200 { return nil }
            let json = try? JSONSerialization.jsonObject(with: cuerpo) as? [String: Any]
            return (json?["error"] as? String) ?? "No se pudo cambiar la foto. Probá de nuevo."
        } catch {
            logger.error("Falló la foto de perfil: \(error)")
            return "Revisá tu conexión y probá de nuevo."
        }
    }

    /// Le pide al servidor que avise a los demás de lo que acabo de hacer. Si falla, no pasa nada grave.
    private func avisarServidor(_ cambio: Cambio) async {
        for evento in Nube.eventos(cambio, uid: uid) {
            await avisarEvento(evento)
        }
    }

    /// El dueño guarda el código del link de invitación del grupo.
    /// Teléfono y precio de varias canchas (spec 015). Las que no tienen datos no vuelven.
    func datosCanchas(_ ids: [String]) async -> [String: DatosCancha] {
        var salida: [String: DatosCancha] = [:]
        for id in ids.prefix(30) where !id.isEmpty {
            if let doc = try? await base.collection("one_canchas_datos").document(id).getDocument(), let datos = doc.data(), let fichas = Fichas.datosCancha(datos) {
                salida[id] = fichas
            }
        }
        return salida
    }

    /// Guarda teléfono y precio de una cancha. Falla si ya cargué esta semana.
    func guardarDatosCancha(id: String, nombre: String, telefono: String, precioHora: Int) async -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else { return false }
        let cuando = Int(Date().timeIntervalSince1970)
        let lote = base.batch()
        let datos: [String: Any] = ["nombre": String(nombre.prefix(60)), "telefono": telefono, "precioHora": precioHora, "actualizado": cuando, "porUid": uid]
        let documento = base.collection("one_canchas_datos").document(id)
        lote.setData(datos, forDocument: documento)
        lote.setData(["cuando": cuando], forDocument: documento.collection("sugerencias").document(uid))
        do {
            try await lote.commit()
            return true
        } catch {
            logger.error("No se pudieron guardar los datos de la cancha: \(error)")
            return false
        }
    }

    func ponerCodigoGrupo(_ grupoId: String, _ codigo: String) async -> Bool {
        do {
            try await grupos.document(grupoId).updateData(["codigo": codigo])
            return true
        } catch {
            logger.error("No se pudo guardar el código del grupo: \(error)")
            return false
        }
    }

    /// Entra a un grupo con el código del link (lo hace el servidor). Devuelve el id del grupo o el error.
    func unirseGrupo(_ codigo: String) async -> (grupoId: String, error: String) {
        guard let url = URL(string: "https://uchalabs.pages.dev/unirse-grupo"), let usuario = Auth.auth().currentUser else { return ("", "Tenés que entrar con tu cuenta.") }
        do {
            let token = try await usuario.getIDToken()
            var pedido = URLRequest(url: url)
            pedido.httpMethod = "POST"
            pedido.setValue("application/json", forHTTPHeaderField: "Content-Type")
            pedido.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
            pedido.httpBody = try JSONEncoder().encode(["codigo": codigo])
            let (cuerpo, _) = try await URLSession.shared.data(for: pedido)
            let json = try? JSONSerialization.jsonObject(with: cuerpo) as? [String: Any]
            if let id = json?["grupoId"] as? String { return (id, "") }
            return ("", (json?["error"] as? String) ?? "No se pudo entrar al grupo.")
        } catch {
            return ("", "Revisá tu conexión y probá de nuevo.")
        }
    }

    /// Para la Tienda: manda un evento suelto (votación cerrada, fotos nuevas).
    func avisarSuelto(_ evento: [String: String]) async { await avisarEvento(evento) }

    /// Manda un solo evento al servidor de avisos.
    private func avisarEvento(_ evento: [String: String]) async {
        guard !Nube.servidorAvisos.isEmpty, let url = URL(string: Nube.servidorAvisos) else { return }
        do {
            guard let usuario = Auth.auth().currentUser else { return }
            let token = try await usuario.getIDToken()
            var pedido = URLRequest(url: url)
            pedido.httpMethod = "POST"
            pedido.setValue("application/json", forHTTPHeaderField: "Content-Type")
            pedido.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
            pedido.httpBody = try JSONEncoder().encode(evento)
            _ = try await URLSession.shared.data(for: pedido)
        } catch {
            logger.error("No se pudo avisar al servidor: \(error)")
        }
    }
    private func invitaciones(_ torneoId: String) -> CollectionReference { torneos.document(torneoId).collection("invitaciones") }
    private func mensajesTorneo(_ torneoId: String) -> CollectionReference { torneos.document(torneoId).collection("mensajes") }
    // Chats privados entre dos amigos.
    private func mensajesAmigo(_ amigoId: String) -> CollectionReference {
        base.collection("one_charlas").document(Nube.charla(uid, amigoId)).collection("mensajes")
    }

    /// Id del chat entre dos personas: los dos ids ordenados, así los dos llegan al mismo.
    static func charla(_ uno: String, _ otro: String) -> String {
        uno < otro ? uno + "_" + otro : otro + "_" + uno
    }
    // Ideas abiertas en pantalla.
    private var escuchaIdeas: ListenerRegistration? = nil
    private var partidos: CollectionReference { base.collection("one_partidos") }
    private var solicitudes: CollectionReference { base.collection("one_solicitudes") }
    private var torneos: CollectionReference { base.collection("one_torneos") }
    // Equipos e inscriptos van adentro de cada torneo.
    private func equipos(_ torneoId: String) -> CollectionReference { torneos.document(torneoId).collection("equipos") }
    private func inscriptos(_ torneoId: String) -> CollectionReference { torneos.document(torneoId).collection("inscriptos") }

    // Los mensajes están guardados adentro de cada partido.
    private func mensajes(_ partidoId: String) -> CollectionReference {
        partidos.document(partidoId).collection("mensajes")
    }

    // MARK: Leer

    // Empieza a escuchar los cambios en vivo.
    func conectar(centro: Coordenada, radioKm: Int, _ avisar: @escaping (Novedad) -> Void) {
        self.avisar = avisar
        escucharZona(centro: centro, radioKm: radioKm)
        // Los que organizo y en los que juego, aunque ya hayan pasado.
        escuchar(partidos.whereField("organizadorId", isEqualTo: uid), conConexion: false) { .propios("organizo", $0.compactMap { Fichas.partido($0.id, $0.datos) }) }
        escuchar(partidos.whereField("aceptados.\(uid)", isGreaterThan: ""), conConexion: false) { .propios("juego", $0.compactMap { Fichas.partido($0.id, $0.datos) }) }
        // Pedidos que hice yo.
        escuchar(solicitudes.whereField("jugadorId", isEqualTo: uid), conConexion: false) { .misPedidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
        // Pedidos para mis partidos.
        escuchar(solicitudes.whereField("organizadorId", isEqualTo: uid), conConexion: false) { .pedidosRecibidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
        // Los que se anotaron por el link en mis partidos, sin tener la app.
        escuchar(anotadosWeb.whereField("organizadorId", isEqualTo: uid), conConexion: false) { .anotadosWeb($0.compactMap { Fichas.anotadoWeb($0.id, $0.datos) }) }
        // Torneos de los últimos 90 días en adelante.
        let hace90: Double = Date().timeIntervalSince1970 - 90.0 * 86400.0
        escuchar(torneos.whereField("fecha", isGreaterThan: hace90), conConexion: false) { .torneos($0.compactMap { Fichas.torneo($0.id, $0.datos) }) }
        // Mis grupos fijos.
        escuchar(grupos.whereField("ids", arrayContains: uid), conConexion: false) { .grupos($0.compactMap { Fichas.grupo($0.id, $0.datos) }) }
        escuchar(grupos.whereField("invitadosIds", arrayContains: uid), conConexion: false) { .gruposInvitado($0.compactMap { Fichas.grupo($0.id, $0.datos) }) }
        // Quién me agregó de amigo.
        escuchar(amistades.whereField("para", isEqualTo: uid), conConexion: false) { fichas in
            .meAgregaron(fichas.compactMap { (ficha: Ficha) -> Persona? in
                guard let de = ficha.datos["de"] as? String else { return nil }
                return Persona(id: de, nombre: ficha.datos["nombre"] as? String ?? "")
            })
        }
    }

    /// Reserva un usuario único. Las reglas no dejan pisar uno que ya es de otro:
    /// si está tomado, la escritura falla y devuelve false. Después libera el anterior.
    func reservarUsuario(_ nuevo: String, anterior: String) async -> Bool {
        let usuarios = base.collection("one_usuarios")
        do {
            let actual = try await usuarios.document(nuevo).getDocument()
            if actual.exists && (actual.data()?["uid"] as? String) != uid { return false }
            try await usuarios.document(nuevo).setData(["uid": uid])
        } catch {
            return false
        }
        if !anterior.isEmpty && anterior != nuevo {
            try? await usuarios.document(anterior).delete()
        }
        return true
    }

    /// Anota mi código de amigo en one_codigos (código -> mi cuenta). false si ya es de otro.
    func reservarCodigo(_ codigo: String) async -> Bool {
        let documento = base.collection("one_codigos").document(codigo)
        do {
            let actual = try await documento.getDocument()
            if actual.exists { return (actual.data()?["uid"] as? String) == uid }
            try await documento.setData(["uid": uid])
            return true
        } catch {
            return false
        }
    }

    /// Entré a One con el link de un amigo: se anota una sola vez, para su logro de Embajador.
    func anotarReferido(por amigo: String) async {
        try? await base.collection("one_referidos").document(uid).setData(["por": amigo, "fecha": Date().timeIntervalSince1970])
    }

    /// Cuántos entraron a One con mi link.
    func contarReferidos() async -> Int {
        let consulta = base.collection("one_referidos").whereField("por", isEqualTo: uid)
        guard let foto = try? await consulta.getDocuments() else { return 0 }
        return foto.documents.count
    }

    /// Busca a alguien por su código de amigo.
    func buscarCodigo(_ codigo: String) async throws -> Persona? {
        // Primero en one_codigos (no se puede listar: hay que saber el código).
        if let dueno = try? await base.collection("one_codigos").document(codigo).getDocument().data()?["uid"] as? String,
           let datos = try await perfiles.document(dueno).getDocument().data(), let perfil = Fichas.perfil(dueno, datos) {
            return Persona(id: perfil.id, nombre: perfil.nombre)
        }
        // Los que todavía no actualizaron la app lo tienen en el perfil.
        let encontrados = try await perfiles.whereField("codigo", isEqualTo: codigo).limit(to: 1).getDocuments()
        guard let documento = encontrados.documents.first, let perfil = Fichas.perfil(documento.documentID, documento.data()) else { return nil }
        return Persona(id: perfil.id, nombre: perfil.nombre)
    }

    /// Canchas patrocinadas que siguen pagas. Son pocas: se leen todas y la app elige la más cercana.
    /// Si falla no se avisa nada: es publicidad, no tiene que molestar.
    private func seguirPatrocinios() {
        guard escuchaPatrocinios == nil else { return }
        let consulta = base.collection("one_patrocinios").whereField("hasta", isGreaterThan: Date().timeIntervalSince1970).limit(to: 100)
        escuchaPatrocinios = registrar(consulta, conConexion: false, { .patrocinios($0.compactMap { Fichas.patrocinio($0.id, $0.datos) }) }) {
            self.escuchaPatrocinios = nil
        }
    }

    /// Ideas de los testers, las 200 más nuevas, mientras la pantalla está abierta.
    func seguirIdeas() {
        guard escuchaIdeas == nil else { return }
        escuchaIdeas = registrar(ideas.order(by: "fecha", descending: true).limit(to: 200), conConexion: false, { .ideas($0.compactMap { Fichas.idea($0.id, $0.datos) }) }) {
            self.escuchaIdeas = nil
            self.avisar(.problema("No se pudieron cargar las ideas. Volvé a abrir la pantalla."))
        }
    }

    func dejarIdeas() {
        escuchaIdeas?.remove()
        escuchaIdeas = nil
    }

    /// Escucha los equipos e inscriptos de un torneo mientras está abierto en pantalla.
    func seguirTorneo(_ id: String) {
        guard torneoAbierto[id] == nil else { return }
        let falla: () -> Void = { self.avisar(.problema("No se pudo cargar el torneo. Volvé a abrirlo.")) }
        torneoAbierto[id] = [
            registrar(equipos(id), conConexion: false, { .equipos(id, $0.compactMap { Fichas.equipo($0.id, torneoId: id, $0.datos) }) }, alCortarse: falla),
            registrar(inscriptos(id), conConexion: false, { .inscriptos(id, $0.compactMap { Fichas.inscripto($0.id, torneoId: id, $0.datos) }) }, alCortarse: falla),
            // Invitaciones que recibí y que mandé como capitán.
            registrar(invitaciones(id).whereField("jugador", isEqualTo: uid), conConexion: false, { .invitaciones(id, true, $0.compactMap { Fichas.invitacion($0.id, torneoId: id, $0.datos) }) }, alCortarse: falla),
            registrar(invitaciones(id).whereField("equipo", isEqualTo: uid), conConexion: false, { .invitaciones(id, false, $0.compactMap { Fichas.invitacion($0.id, torneoId: id, $0.datos) }) }, alCortarse: falla),
            // Resultados que cargaron los capitanes. Si se corta, no es grave: el organizador puede cargar igual.
            registrar(torneos.document(id).collection("resultados"), conConexion: false, { .resultadosCapitanes(id, $0.compactMap { Fichas.resultadoCapitan(torneoId: id, $0.datos) }) }, alCortarse: { })
        ]
    }

    func dejarTorneo(_ id: String) {
        for escucha in torneoAbierto[id] ?? [] { escucha.remove() }
        torneoAbierto[id] = nil
    }

    /// El chat del torneo, mientras está abierto. Lo leen quien organiza y los anotados.
    func seguirChatTorneo(_ id: String) {
        let clave = "torneo:" + id
        guard chats[clave] == nil else { return }
        chats[clave] = registrar(mensajesTorneo(id), conConexion: false, { .mensajesTorneo(id, $0.compactMap { Fichas.mensaje($0.id, partidoId: clave, $0.datos) }) }) {
            self.chats[clave] = nil
        }
    }

    /// El chat de un grupo, mientras está abierto.
    func seguirChatGrupo(_ grupoId: String) {
        let clave = "grupo:" + grupoId
        guard chats[clave] == nil else { return }
        chats[clave] = registrar(grupos.document(grupoId).collection("mensajes"), conConexion: false, { .mensajesGrupo(grupoId, $0.compactMap { Fichas.mensaje($0.id, partidoId: clave, $0.datos) }) }) {
            self.chats[clave] = nil
        }
    }

    /// Las encuestas de un grupo, mientras se mira el grupo.
    func seguirEncuestas(_ grupoId: String) {
        let clave = "encuestas:" + grupoId
        guard chats[clave] == nil else { return }
        chats[clave] = registrar(grupos.document(grupoId).collection("encuestas"), conConexion: false, { .encuestas(grupoId, $0.compactMap { Fichas.encuesta($0.id, grupoId: grupoId, $0.datos) }) }) {
            self.chats[clave] = nil
        }
    }

    func dejarEncuestas(_ grupoId: String) {
        let clave = "encuestas:" + grupoId
        chats[clave]?.remove()
        chats[clave] = nil
    }

    func dejarChatGrupo(_ grupoId: String) {
        let clave = "grupo:" + grupoId
        chats[clave]?.remove()
        chats[clave] = nil
    }

    /// Votos a la figura de un partido.
    func traerVotos(_ partidoId: String) async throws -> [Voto] {
        let lista = try await votos.whereField("partidoId", isEqualTo: partidoId).getDocuments()
        return lista.documents.compactMap { Fichas.voto($0.data()) }
    }

    /// Los promedios que le pusieron a un jugador (nil si todavía no tiene).
    func traerNotas(_ jugadorId: String) async throws -> Notas? {
        let documento = try await notas.document(jugadorId).getDocument()
        guard let datos = documento.data() else { return nil }
        return Fichas.notas(datos)
    }

    /// A quiénes ya califiqué en un partido.
    func traerMisCalificaciones(_ partidoId: String, yo: String) async throws -> [String] {
        let lista = try await calificaciones.whereField("votante", isEqualTo: yo).whereField("partidoId", isEqualTo: partidoId).getDocuments()
        return lista.documents.compactMap { $0.data()["elegido"] as? String }
    }

    /// Cuántas veces votaron a alguien como figura.
    func traerVotosRecibidos(_ jugadorId: String) async throws -> Int {
        let lista = try await votos.whereField("elegido", isEqualTo: jugadorId).getDocuments()
        return lista.documents.count
    }

    /// El chat con un amigo, mientras está abierto.
    func seguirChatAmigo(_ amigoId: String) {
        let clave = "amigo:" + amigoId
        guard chats[clave] == nil else { return }
        chats[clave] = registrar(mensajesAmigo(amigoId), conConexion: false, { .mensajesAmigo(amigoId, $0.compactMap { Fichas.mensaje($0.id, partidoId: clave, $0.datos) }) }) {
            self.chats[clave] = nil
        }
    }

    func dejarChatAmigo(_ amigoId: String) {
        let clave = "amigo:" + amigoId
        chats[clave]?.remove()
        chats[clave] = nil
    }

    func dejarChatTorneo(_ id: String) {
        let clave = "torneo:" + id
        chats[clave]?.remove()
        chats[clave] = nil
    }

    /// Lee una vez los partidos ya jugados y los perfiles, para armar el ranking.
    func traerRanking() async throws -> DatosRanking {
        let ahora: Double = Date().timeIntervalSince1970
        // La temporada: los últimos 90 días. Así la lectura no crece para siempre.
        let inicio: Double = ahora - Ranking.diasTemporada * 86400.0
        // Solo los abiertos: los privados y de grupo no los puede listar cualquiera.
        let jugados = try await partidos.whereField("privado", isEqualTo: false).whereField("grupoId", isEqualTo: "")
            .whereField("fecha", isGreaterThan: inicio).whereField("fecha", isLessThan: ahora).getDocuments()
        let lista: [Partido] = jugados.documents.compactMap { Fichas.partido($0.documentID, $0.data()) }
        // Solo los perfiles de quienes jugaron, no los de toda la app.
        var ids = Set<String>()
        for partido in lista where !partido.cancelado {
            ids.insert(partido.organizadorId)
            for id in partido.aceptados.keys { ids.insert(id) }
        }
        // De a 30 perfiles por consulta (lo máximo que deja Firestore), en vez de uno por uno: mucho más rápido.
        let todos: [String] = Array(ids.sorted().prefix(400))
        var fichas: [FichaRanking] = []
        var desde = 0
        while desde < todos.count {
            // [Any]: así lo pide Firestore para "in" (en Android, una lista de textos no sirve).
            var tanda: [Any] = []
            var i = desde
            while i < todos.count && i < desde + 30 {
                tanda.append(todos[i])
                i += 1
            }
            desde = i
            if let encontrados = try? await perfiles.whereField(FieldPath.documentID(), in: tanda).getDocuments() {
                for documento in encontrados.documents {
                    if let perfil = Fichas.perfil(documento.documentID, documento.data()) {
                        fichas.append(FichaRanking(id: perfil.id, nombre: perfil.nombre, zona: perfil.zona))
                    }
                }
            }
        }
        let marcadas = try await faltas.whereField("tipo", isEqualTo: TipoFalta.noVino.rawValue).whereField("fecha", isGreaterThan: inicio).getDocuments()
        let noVinieron: Set<String> = Set(marcadas.documents.compactMap { Fichas.falta($0.data())?.id })
        return DatosRanking(partidos: lista, fichas: fichas, noVinieron: noVinieron)
    }

    /// Las faltas de alguien, para su reputación.
    func traerFaltas(_ jugadorId: String) async throws -> [Falta] {
        let encontradas = try await faltas.whereField("jugadorId", isEqualTo: jugadorId).getDocuments()
        return encontradas.documents.compactMap { Fichas.falta($0.data()) }
    }

    /// Las faltas que marqué en un partido mío.
    func traerFaltasDe(partido partidoId: String) async throws -> [Falta] {
        let encontradas = try await faltas.whereField("partidoId", isEqualTo: partidoId).getDocuments()
        return encontradas.documents.compactMap { Fichas.falta($0.data()) }
    }

    // Deja de escuchar todo, al cerrar la sesión.
    func desconectar() {
        escuchaZona?.remove()
        escuchaZona = nil
        // Que no se vuelva a abrir sola después de salir.
        zonaCentro = nil
        for escucha in escuchas { escucha.remove() }
        for escucha in chats.values { escucha.remove() }
        for lista in torneoAbierto.values { for escucha in lista { escucha.remove() } }
        torneoAbierto = [:]
        escuchaIdeas?.remove()
        escuchaIdeas = nil
        escuchaPatrocinios?.remove()
        escuchaPatrocinios = nil
        escuchas = []
        chats = [:]
        misChats = []
        avisar = { _ in }
    }

    // Abre una conexión y la guarda en la lista.
    // Escucha de los partidos de la zona: se rehace si la persona cambia de zona.
    private var escuchaZona: ListenerRegistration? = nil
    private var escuchaPatrocinios: ListenerRegistration? = nil
    private var escuchaVisibles: ListenerRegistration? = nil
    // Sin cuenta solo se ven los partidos abiertos a todos (ni privados ni de grupo).
    private var soloPublicos: Bool = false
    // La zona que se está escuchando, para volver a abrirla si Firestore corta la escucha.
    private var zonaCentro: Coordenada? = nil
    private var zonaRadio: Int = 5
    private var intentosZona: Int = 0

    /// Sin cuenta: solo los partidos públicos de la zona. Nada más se lee ni se escribe.
    func conectarVisitante(centro: Coordenada, radioKm: Int, _ avisar: @escaping (Novedad) -> Void) {
        self.avisar = avisar
        soloPublicos = true
        escucharZona(centro: centro, radioKm: radioKm)
    }

    /// Solo los partidos futuros en una franja alrededor de la zona, no los de todo el país.
    /// La franja es de latitud (Firestore filtra por un rango por campo): al menos 50 km para cada lado.
    func escucharZona(centro: Coordenada, radioKm: Int) {
        seguirPatrocinios()
        zonaCentro = centro
        zonaRadio = radioKm
        intentosZona = 0
        abrirZona()
    }

    private func abrirZona() {
        guard let centro = zonaCentro else { return }
        escuchaZona?.remove()
        // 86400 segundos son un día: no trae partidos más viejos.
        let ayer: Double = Date().timeIntervalSince1970 - 86400.0
        // Un grado de latitud son unos 111 km.
        let grados: Double = Double(max(zonaRadio * 2, 50)) / 111.0
        var consulta: Query = partidos
            .whereField("latitud", isGreaterThan: centro.latitud - grados)
            .whereField("latitud", isLessThan: centro.latitud + grados)
            .whereField("fecha", isGreaterThan: ayer)
        // Las reglas solo dejan ver estos a quien no tiene cuenta, así que hay que pedirlos así.
        // Las reglas solo dejan listar así los abiertos a todos: los privados y de grupo vienen aparte.
        consulta = consulta.whereField("privado", isEqualTo: false).whereField("grupoId", isEqualTo: "")
        // compactMap convierte cada documento y descarta los que están mal. Esta escucha también avisa si hay conexión.
        escuchaZona = registrar(consulta, conConexion: true, { .partidos($0.compactMap { Fichas.partido($0.id, $0.datos) }) }) {
            self.reintentarZona()
        }
        // Con cuenta: además, los privados y de grupo que me dejan ver (de cualquier zona).
        if !soloPublicos && escuchaVisibles == nil && !uid.isEmpty {
            let visibles = partidos.whereField("visibles", arrayContains: uid).whereField("fecha", isGreaterThan: ayer)
            escuchaVisibles = registrar(visibles, conConexion: false, { .propios("visibles", $0.compactMap { Fichas.partido($0.id, $0.datos) }) }) {
                self.escuchaVisibles = nil
            }
        }
    }

    /// Si Firestore corta la escucha de la zona (por ejemplo, mientras se arma un índice), se vuelve a abrir
    /// unas veces, esperando cada vez más. Si Firestore contestó con un error, hay internet: no es "Sin conexión".
    private func reintentarZona() {
        escuchaZona = nil
        avisar(.conexion(true))
        intentosZona += 1
        guard intentosZona <= 5 else {
            avisar(.problema("No se pudieron cargar los partidos. Cerrá la app y volvé a abrirla en un rato."))
            return
        }
        let intento = intentosZona
        Task { @MainActor in
            // 3 segundos, 6, 9... (la unidad es nanosegundos).
            let espera: Double = Double(intento) * 3_000_000_000.0
            try? await Task.sleep(nanoseconds: UInt64(espera))
            // Solo si nadie la abrió de nuevo mientras tanto (por ejemplo, al cambiar de zona).
            if self.escuchaZona == nil { self.abrirZona() }
        }
    }

    /// Un partido suelto (por ejemplo, el de un enlace que llegó por WhatsApp), aunque sea de otra zona.
    func traerPartido(_ id: String) async throws -> Partido? {
        let documento = try await partidos.document(id).getDocument()
        guard let datos = documento.data() else { return nil }
        return Fichas.partido(id, datos)
    }

    private func escuchar(_ consulta: Query, conConexion: Bool, _ convertir: @escaping ([Ficha]) -> Novedad) {
        escuchas.append(registrar(consulta, conConexion: conConexion, convertir) {
            self.avisar(.problema("No se pudieron cargar los datos. Cerrá la app y volvé a abrirla."))
        })
    }

    // Conecta una consulta con Firestore. @escaping: esas funciones se van a usar más tarde.
    private func registrar(_ consulta: Query, conConexion: Bool, _ convertir: @escaping ([Ficha]) -> Novedad, alCortarse: @escaping () -> Void) -> ListenerRegistration {
        // Firestore llama a esto al principio y cada vez que algo cambia.
        // Con includeMetadataChanges avisa también cuando se corta o vuelve la conexión.
        return consulta.addSnapshotListener(includeMetadataChanges: conConexion) { (foto: QuerySnapshot?, error: Error?) in
            if let error {
                // Firebase no reintenta una escucha rechazada: queda cortada para siempre.
                logger.error("Se cortó una escucha de Firestore: \(error)")
                Metricas.error(error, en: "escucha")
                Task { @MainActor in alCortarse() }
                return
            }
            guard let foto else { return }
            // map transforma cada documento en una Ficha.
            let fichas: [Ficha] = foto.documents.map { Ficha(id: $0.documentID, datos: $0.data()) }
            // isFromCache: los datos salen de la copia del teléfono y no del servidor.
            let alDia: Bool = !foto.metadata.isFromCache
            // Convierte las fichas y avisa a la Tienda.
            Task { @MainActor in
                self.avisar(convertir(fichas))
                if conConexion { self.avisar(.conexion(alDia)) }
            }
        }
    }

    /// Escucha los chats en los que participo y deja los demás.
    func seguirChats(_ ids: [String]) {
        misChats = ids
        // Cierra los chats que ya no corresponden.
        for id in Array(chats.keys) where !ids.contains(id) {
            chats[id]?.remove()
            chats[id] = nil
        }
        // Abre los nuevos.
        for id in ids where chats[id] == nil {
            escucharChat(id)
        }
    }

    // Escucha los mensajes de un partido.
    private func escucharChat(_ id: String) {
        chats[id] = registrar(mensajes(id), conConexion: false, { .mensajes(id, $0.compactMap { Fichas.mensaje($0.id, partidoId: id, $0.datos) }) }) {
            self.reintentarChat(id)
        }
    }

    /// Un partido recién creado aparece acá antes de llegar al servidor, que por eso rechaza el chat. Hay que insistir.
    private func reintentarChat(_ id: String) {
        // Olvida la conexión rota.
        chats[id] = nil
        // Suma un intento. Si era el primero, parte de 0.
        let intento = (intentos[id] ?? 0) + 1
        intentos[id] = intento
        // Después de 5 intentos se rinde.
        guard intento <= 5 else { return }
        Task { @MainActor in
            // Espera cada vez más: 1 segundo, 2, 3... (la unidad es nanosegundos).
            let espera: Double = Double(intento) * 1_000_000_000.0
            try? await Task.sleep(nanoseconds: UInt64(espera))
            // Solo si todavía hace falta.
            if misChats.contains(id) && chats[id] == nil { escucharChat(id) }
        }
    }

    // Trae el perfil de quien pidió sumarse.
    func traerJugador(_ id: String) {
        Task { @MainActor in
            do {
                // Lee el documento una sola vez, sin quedarse escuchando.
                let documento = try await perfiles.document(id).getDocument()
                // Sigue solo si existe y se pudo convertir.
                if let datos = documento.data(), let perfil = Fichas.perfil(id, datos) {
                    avisar(.jugador(Jugador(id: id, nombre: perfil.nombre, puestos: perfil.puestos, zona: perfil.zona, presentacion: perfil.presentacion, tester: perfil.tester, usuario: perfil.usuario)))
                }
            } catch {
                logger.error("No se pudo leer el perfil de un jugador: \(error)")
            }
        }
    }

    /// Partidos donde organizó o jugó alguien, para su perfil público (números, carta y logros).
    func traerPartidosDe(_ uid: String) async throws -> [Partido] {
        let organizo = try await partidos.whereField("organizadorId", isEqualTo: uid).limit(to: 300).getDocuments()
        let jugo = try await partidos.whereField("aceptados.\(uid)", isGreaterThan: "").limit(to: 300).getDocuments()
        var porId: [String: Partido] = [:]
        for documento in organizo.documents + jugo.documents {
            if let partido = Fichas.partido(documento.documentID, documento.data()) { porId[partido.id] = partido }
        }
        return Array(porId.values)
    }

    /// nil si la cuenta todavía no tiene perfil.
    func traerPerfil() async throws -> Perfil? {
        let documento = try await perfiles.document(uid).getDocument()
        guard let datos = documento.data(), let perfil = Fichas.perfil(uid, datos) else { return nil }
        // Suma lo privado. Si todavía no existe, quedan los amigos viejos del perfil.
        guard let privado = try await privados.document(uid).getDocument().data() else { return perfil }
        return Fichas.conPrivado(privado, perfil)
    }

    // MARK: Escribir

    // setData crea el documento, o lo reemplaza si ya existía.
    func guardarPerfil(_ perfil: Perfil) async throws {
        // Lo público y lo privado juntos.
        let lote = base.batch()
        lote.setData(Fichas.datos(perfil), forDocument: perfiles.document(uid))
        lote.setData(Fichas.privado(perfil), forDocument: privados.document(uid))
        try await lote.commit()
    }

    // MARK: Borrar la cuenta

    /// Borra todo lo que guardó la persona. Si se corta en el medio, se puede repetir desde el principio.
    func borrarTodo() async throws {
        // source: .server exige conexión, para no trabajar con la copia del teléfono.
        // 1. Sus mensajes, en los chats de cualquier partido.
        #if SKIP
        let todosLosMensajes: Query = base.collectionGroup(collectionId: "mensajes")
        #else
        let todosLosMensajes: Query = base.collectionGroup("mensajes")
        #endif
        let escritos = try await todosLosMensajes.whereField("autorId", isEqualTo: uid).getDocuments(source: .server)
        for documento in escritos.documents {
            try await documento.reference.delete()
        }
        // 2. Los partidos que organizó se cancelan y quedan sin su nombre. No se borran, para que los demás se enteren.
        let organizados = try await partidos.whereField("organizadorId", isEqualTo: uid).getDocuments(source: .server)
        for documento in organizados.documents {
            try await documento.reference.updateData(["cancelado": true, "organizadorNombre": "Cuenta eliminada"])
        }
        // 3. Sus pedidos. Si estaba aceptado, también libera el lugar.
        let pedidos = try await solicitudes.whereField("jugadorId", isEqualTo: uid).getDocuments(source: .server)
        let mios: [Solicitud] = pedidos.documents.compactMap { Fichas.solicitud($0.documentID, $0.data()) }
        // Las bajas van al final, ya sin perfil: así se puede aunque falte poco para el partido.
        // 4. Torneos: sale de todos, y los que organiza se cancelan sin su nombre. El nombre de su equipo queda.
        let todos = try await torneos.getDocuments(source: .server)
        for documento in todos.documents {
            try await inscriptos(documento.documentID).document(uid).delete()
            let datos = documento.data()
            guard datos["organizadorId"] as? String == uid else { continue }
            // Si todavía no terminó, también se cancela.
            let abierto = [EstadoTorneo.inscripcion.rawValue, EstadoTorneo.jugando.rawValue].contains(datos["estado"] as? String ?? "")
            var cambio: [String: Any] = ["organizadorNombre": "Cuenta eliminada"]
            if abierto { cambio["estado"] = EstadoTorneo.cancelado.rawValue }
            try await documento.reference.updateData(cambio)
        }
        // 5. Avisos de amistad, enviados y recibidos, e ideas.
        for campo in ["de", "para"] {
            let avisos = try await amistades.whereField(campo, isEqualTo: uid).getDocuments(source: .server)
            for documento in avisos.documents { try await documento.reference.delete() }
        }
        let mias = try await ideas.whereField("autorId", isEqualTo: uid).getDocuments(source: .server)
        for documento in mias.documents { try await documento.reference.delete() }
        // Sus votos a la figura, y sus grupos: borra los que creó y sale de los demás.
        let votados = try await votos.whereField("votante", isEqualTo: uid).getDocuments(source: .server)
        for documento in votados.documents { try await documento.reference.delete() }
        let misGrupos = try await grupos.whereField("ids", arrayContains: uid).getDocuments(source: .server)
        for documento in misGrupos.documents {
            if documento.data()["duenoId"] as? String == uid {
                try await documento.reference.delete()
            } else {
                try await escribir(.salirGrupo(documento.documentID))
            }
        }
        // La foto de perfil, en el servidor. Si falla, sigue: no frena el borrado.
        _ = await borrarFoto()
        // Sus fotos de partidos, también en el servidor.
        _ = await fotoPartido("mias", datos: nil, borrar: "")
        // Lo que contó en el feed de amigos.
        await borrarMiActividad()
        // 6. Lo privado, el perfil, y recién después los pedidos rechazados: las reglas no dejan borrarlos a quien sigue usando la app.
        try await tokens.document(uid).delete()
        try await privados.document(uid).delete()
        try await perfiles.document(uid).delete()
        for solicitud in mios where solicitud.estado != .rechazada {
            try await escribir(.baja(solicitud))
        }
        for solicitud in mios where solicitud.estado == .rechazada {
            try await solicitudes.document(solicitud.id).delete()
        }
        // Sus faltas también se borran.
        let misFaltas = try await faltas.whereField("jugadorId", isEqualTo: uid).getDocuments(source: .server)
        for documento in misFaltas.documents { try await documento.reference.delete() }
        // Las notas que puso y sus promedios.
        let puestas = try await calificaciones.whereField("votante", isEqualTo: uid).getDocuments(source: .server)
        for documento in puestas.documents { try await documento.reference.delete() }
        try await notas.document(uid).delete()
    }

    // Guarda un cambio. Si Firestore lo rechaza, muestra un aviso.
    func enviar(_ cambio: Cambio) {
        Task { @MainActor in
            do {
                try await escribir(cambio)
                // Ya quedó guardado: recién ahora el servidor puede comprobarlo y avisar.
                await avisarServidor(cambio)
            } catch {
                logger.error("Firestore rechazó un cambio: \(error)")
                Metricas.error(error, en: "cambio \(Nube.nombre(cambio))")
                avisar(.problema("Revisá tu conexión y probá de nuevo."))
            }
        }
    }

    /// Nombre corto del cambio, para saber cuál falló (sin datos de nadie).
    static func nombre(_ cambio: Cambio) -> String {
        let completo = "\(cambio)"
        return String((completo.split(separator: "(").first.map { String($0) } ?? completo).prefix(40))
    }

    // Qué se escribe en cada caso.
    private func escribir(_ cambio: Cambio) async throws {
        switch cambio {
        case .perfil(let perfil):
            try await guardarPerfil(perfil)
        case .partido(let partido):
            try await partidos.document(partido.id).setData(Fichas.datos(partido))
        case .cancelacion(let id):
            // updateData cambia solo ese campo.
            try await partidos.document(id).updateData(["cancelado": true])
        case .pedido(let solicitud):
            try await solicitudes.document(solicitud.id).setData(Fichas.datos(solicitud))
        case .baja(let solicitud):
            // Las dos escrituras van juntas: se guardan ambas o ninguna.
            // batch junta varias escrituras en una.
            let lote = base.batch()
            // Borra el pedido.
            lote.deleteDocument(solicitudes.document(solicitud.id))
            // Si ya estaba aceptado, también lo saca del partido.
            if solicitud.estado == .aceptada {
                lote.updateData(["aceptados.\(uid)": FieldValue.delete()], forDocument: partidos.document(solicitud.partidoId))
            }
            try await lote.commit()
        case .bajaTarde(let solicitud, let falta):
            let lote = base.batch()
            lote.deleteDocument(solicitudes.document(solicitud.id))
            lote.updateData(["aceptados.\(uid)": FieldValue.delete()], forDocument: partidos.document(solicitud.partidoId))
            lote.setData(Fichas.datos(falta), forDocument: faltas.document(falta.id))
            try await lote.commit()
        case .sacar(let solicitud):
            let lote = base.batch()
            lote.updateData(["estado": EstadoSolicitud.rechazada.rawValue], forDocument: solicitudes.document(solicitud.id))
            lote.updateData(["aceptados.\(solicitud.jugadorId)": FieldValue.delete()], forDocument: partidos.document(solicitud.partidoId))
            try await lote.commit()
        case .edicion(let partido):
            let completo = Fichas.datos(partido)
            var cambios: [String: Any] = [:]
            for clave in ["fecha", "direccion", "cupos", "precio", "nota", "nivel", "tipo", "alias", "esperaAutomatica", "fijo"] { cambios[clave] = completo[clave] }
            // El pago al reemplazo, igual que gratis: solo se guarda si hay.
            cambios["pagoJugador"] = partido.pagoJugador > 0 ? (partido.pagoJugador as Any) : (FieldValue.delete() as Any)
            cambios["cadaDias"] = completo["cadaDias"] ?? (FieldValue.delete() as Any)
            cambios["vecesFijo"] = completo["vecesFijo"] ?? (FieldValue.delete() as Any)
            // Quién lo ve se actualiza al editar (por si sumó amigos o gente al grupo).
            if partido.privado || !partido.grupoId.isEmpty { cambios["visibles"] = partido.visibles }
            // Gratis se guarda solo en true: si dejó de serlo, se borra.
            cambios["gratis"] = partido.gratis ? (true as Any) : (FieldValue.delete() as Any)
            try await partidos.document(partido.id).updateData(cambios)
        case .visibles(let id, let lista):
            try await partidos.document(id).updateData(["visibles": lista])
        case .falta(let falta):
            try await faltas.document(falta.id).setData(Fichas.datos(falta))
        case .bajaFalta(let falta):
            try await faltas.document(falta.id).delete()
        case .respuesta(let solicitud):
            let lote = base.batch()
            // Guarda la respuesta en el pedido.
            lote.updateData(["estado": solicitud.estado.rawValue], forDocument: solicitudes.document(solicitud.id))
            // Si se aceptó, anota al jugador en el partido.
            if solicitud.estado == .aceptada {
                lote.updateData(["aceptados.\(solicitud.jugadorId)": solicitud.posicion.rawValue], forDocument: partidos.document(solicitud.partidoId))
            }
            try await lote.commit()
        case .mensaje(let mensaje):
            try await mensajes(mensaje.partidoId).document(mensaje.id).setData(Fichas.datos(mensaje))
        case .torneo(let torneo):
            try await torneos.document(torneo.id).setData(Fichas.datos(torneo))
        case .equipo(let equipo, let capitan):
            // Juntos: el equipo y su capitán anotado en él.
            let lote = base.batch()
            lote.setData(["nombre": equipo.nombre], forDocument: equipos(equipo.torneoId).document(equipo.id))
            lote.setData(Fichas.datos(capitan), forDocument: inscriptos(capitan.torneoId).document(capitan.id))
            try await lote.commit()
        case .bajaEquipo(let equipo):
            try await equipos(equipo.torneoId).document(equipo.id).delete()
        case .inscripto(let inscripto):
            try await inscriptos(inscripto.torneoId).document(inscripto.id).setData(Fichas.datos(inscripto))
        case .bajaInscripto(let inscripto):
            try await inscriptos(inscripto.torneoId).document(inscripto.id).delete()
        case .reporte(let reporte):
            try await reportes.document(reporte.id).setData(Fichas.datos(reporte))
        case .amistad(let miNombre, let para):
            try await amistades.document(uid + "_" + para).setData(["de": uid, "para": para, "nombre": miNombre])
        case .amistadVista(let de):
            try await amistades.document(de + "_" + uid).delete()
        case .invitacion(let invitacion):
            try await invitaciones(invitacion.torneoId).document(invitacion.id).setData(Fichas.datos(invitacion))
        case .resultadoCapitan(let r):
            try await torneos.document(r.torneoId).collection("resultados").document(r.id).setData(Fichas.datos(r))
        case .bajaInvitacion(let invitacion):
            try await invitaciones(invitacion.torneoId).document(invitacion.id).delete()
        case .mensajeTorneo(let torneoId, let mensaje):
            try await mensajesTorneo(torneoId).document(mensaje.id).setData(Fichas.datos(mensaje))
        case .mensajeAmigo(let amigoId, let mensaje):
            try await mensajesAmigo(amigoId).document(mensaje.id).setData(Fichas.datos(mensaje))
        case .confirmo(let partidoId):
            try await partidos.document(partidoId).updateData(["confirmados.\(uid)": true])
        case .llegue(let partidoId):
            try await partidos.document(partidoId).updateData(["llegaron.\(uid)": true])
        case .pagos(let partidoId, let mapa):
            try await partidos.document(partidoId).updateData(["pagaron": mapa])
        case .equipos(let partidoId, let mapa):
            try await partidos.document(partidoId).updateData(["equipos": mapa])
        case .grupo(let grupo):
            try await grupos.document(grupo.id).setData(Fichas.datos(grupo))
        case .bajaGrupo(let id):
            try await grupos.document(id).delete()
        case .salirGrupo(let id):
            try await grupos.document(id).updateData(["miembros.\(uid)": FieldValue.delete(), "ids": FieldValue.arrayRemove([uid])])
        case .invitarGrupo(let id, let persona):
            try await grupos.document(id).updateData(["invitados.\(persona.id)": String(persona.nombre.prefix(40)), "invitadosIds": FieldValue.arrayUnion([persona.id])])
        case .desinvitarGrupo(let id, let persona):
            try await grupos.document(id).updateData(["invitados.\(persona)": FieldValue.delete(), "invitadosIds": FieldValue.arrayRemove([persona])])
        case .sacarDeGrupo(let id, let persona):
            try await grupos.document(id).updateData(["miembros.\(persona)": FieldValue.delete(), "ids": FieldValue.arrayRemove([persona])])
        case .aceptarGrupo(let id, let miNombre):
            try await grupos.document(id).updateData(["miembros.\(uid)": String(miNombre.prefix(40)), "ids": FieldValue.arrayUnion([uid]), "invitados.\(uid)": FieldValue.delete(), "invitadosIds": FieldValue.arrayRemove([uid])])
        case .rechazarGrupo(let id):
            try await grupos.document(id).updateData(["invitados.\(uid)": FieldValue.delete(), "invitadosIds": FieldValue.arrayRemove([uid])])
        case .mensajeGrupo(let grupoId, let mensaje):
            try await grupos.document(grupoId).collection("mensajes").document(mensaje.id).setData(Fichas.datos(mensaje))
        case .reaccion(let tipo, let chatId, let mensajeId, let emoji):
            let coleccion: CollectionReference
            switch tipo {
            case "torneo": coleccion = mensajesTorneo(chatId)
            case "amigo": coleccion = mensajesAmigo(chatId)
            case "grupo": coleccion = grupos.document(chatId).collection("mensajes")
            default: coleccion = mensajes(chatId)
            }
            let valor: Any = emoji.isEmpty ? FieldValue.delete() : emoji
            try await coleccion.document(mensajeId).updateData(["reacciones.\(uid)": valor])
        case .encuesta(let e):
            try await grupos.document(e.grupoId).collection("encuestas").document(e.id).setData(Fichas.datos(e))
        case .votar(let grupoId, let encuestaId, let opcion):
            try await grupos.document(grupoId).collection("encuestas").document(encuestaId).updateData(["votos.\(uid)": opcion])
        case .figura(let voto):
            try await votos.document(voto.id).setData(Fichas.datos(voto))
        case .calificacion(let calificacion):
            try await calificaciones.document(calificacion.id).setData(Fichas.datos(calificacion))
        case .meSumo(let solicitud):
            let lote = base.batch()
            lote.setData(Fichas.datos(solicitud), forDocument: solicitudes.document(solicitud.id))
            lote.updateData(["aceptados.\(uid)": solicitud.posicion.rawValue], forDocument: partidos.document(solicitud.partidoId))
            try await lote.commit()
        case .resultado(let r):
            try await resultados.document(r.partidoId).setData(Fichas.datos(r))
        case .validacion(let partidoId, let v):
            try await resultados.document(partidoId).collection("validaciones").document(uid).setData(["deAcuerdo": v.deAcuerdo, "version": v.version])
        case .vinculo(let partidoId, let rivalId, let equipo):
            try await partidos.document(partidoId).updateData(["vsId": rivalId, "equipo": equipo])
        case .idea(let idea):
            try await ideas.document(idea.id).setData(Fichas.datos(idea))
        case .bajaIdea(let id):
            try await ideas.document(id).delete()
        case .voto(let id, let sumo):
            try await ideas.document(id).updateData(["votos": sumo ? FieldValue.arrayUnion([uid]) : FieldValue.arrayRemove([uid])])
        case .yaPague(_):
            // No hay nada que guardar: el servidor le avisa a quien organiza.
            break
        case .problema(let p):
            try await problemas.document(p.id).setData(Fichas.datos(p))
        case .urgente(_, _):
            // No hay nada que guardar: el servidor avisa y lo anota en el partido.
            break
        case .guardados(let partidoId, let guardados, _):
            try await partidos.document(partidoId).updateData(["reservados": guardados])
        case .anotadoWeb(let anotado, let guardados):
            // Si se acepta, su lugar queda guardado; en los dos casos se borra el pedido.
            let lote = base.batch()
            if let guardados { lote.updateData(["reservados": guardados], forDocument: partidos.document(anotado.partidoId)) }
            lote.deleteDocument(anotadosWeb.document(anotado.id))
            try await lote.commit()
        case .cortarFijo(let partidoId):
            try await partidos.document(partidoId).updateData(["fijo": false])
        }
    }
}

/// Un documento de Firestore.
struct Ficha {
    // Nombre del documento.
    let id: String
    // Campos del documento. Any: el valor puede ser de cualquier tipo.
    let datos: [String: Any]
}

/// Pasa los modelos a documentos de Firestore y al revés. Devuelve nil si al documento le falta algo.
enum Fichas {
    static func datos(_ perfil: Perfil) -> [String: Any] {
        // Cada campo con su valor, como se ve en la consola de Firebase.
        return [
            "nombre": perfil.nombre, "puestos": perfil.puestos, "zona": perfil.zona,
            // Se guarda el punto redondeado, no el exacto.
            "latitud": perfil.punto.aproximada.latitud, "longitud": perfil.punto.aproximada.longitud,
            "radioKm": perfil.radioKm, "appMapas": perfil.appMapas.rawValue, "presentacion": perfil.presentacion,
            // El código de amigo ya no va acá (lo vería cualquiera): está en lo privado y en one_codigos.
            "tester": perfil.tester == true, "usuario": perfil.usuario
        ]
    }

    /// Lo que solo ve su dueño.
    static func privado(_ perfil: Perfil) -> [String: Any] {
        return ["amigos": perfil.amigos ?? [String: String](), "bloqueados": perfil.bloqueados ?? [String: String](), "codigo": perfil.codigo]
    }

    /// El perfil con sus amigos y bloqueados.
    static func conPrivado(_ datos: [String: Any], _ original: Perfil) -> Perfil {
        var perfil = original
        perfil.amigos = amigos(datos["amigos"])
        var bloqueados: [String: String] = [:]
        if let mapa = datos["bloqueados"] as? [String: Any] {
            for (id, nombre) in mapa { bloqueados[id] = texto(nombre) }
        }
        perfil.bloqueados = bloqueados.isEmpty ? nil : bloqueados
        let codigo = texto(datos["codigo"])
        if !codigo.isEmpty { perfil.codigo = codigo }
        return perfil
    }

    static func anotadoWeb(_ id: String, _ datos: [String: Any]) -> AnotadoWeb? {
        guard let partidoId = datos["partidoId"] as? String, let organizadorId = datos["organizadorId"] as? String,
              let nombre = datos["nombre"] as? String, !nombre.isEmpty,
              let posicion = Posicion(rawValue: texto(datos["posicion"])) else { return nil }
        return AnotadoWeb(id: id, partidoId: partidoId, organizadorId: organizadorId, nombre: nombre, posicion: posicion,
                          fecha: Date(timeIntervalSince1970: numero(datos["fecha"]) ?? 0.0))
    }

    static func datos(_ p: Problema) -> [String: Any] {
        return [
            "autorId": p.autorId, "texto": p.texto, "version": p.version,
            "plataforma": p.plataforma, "sistema": p.sistema, "fecha": p.fecha.timeIntervalSince1970
        ]
    }

    static func datos(_ reporte: Reporte) -> [String: Any] {
        return [
            "autorId": reporte.autorId, "reportadoId": reporte.reportadoId, "reportadoNombre": reporte.reportadoNombre,
            "motivo": reporte.motivo.rawValue, "detalle": reporte.detalle, "contexto": reporte.contexto,
            "fecha": reporte.fecha.timeIntervalSince1970
        ]
    }

    // Al revés: de documento a Perfil.
    static func perfil(_ id: String, _ datos: [String: Any]) -> Perfil? {
        // as? prueba si el valor es de ese tipo. Sin nombre, el perfil no sirve.
        guard let nombre = datos["nombre"] as? String else { return nil }
        var puestos: [String: String] = [:]
        // Formato nuevo: un puesto por tipo de partido.
        if let mapa = datos["puestos"] as? [String: Any] {
            for (formato, posicion) in mapa { puestos[formato] = texto(posicion) }
        } else if let unica = Posicion(rawValue: texto(datos["posicion"])) {
            // Formato viejo: un solo puesto para todo.
            puestos = Puestos.desde(unica)
        }
        return Perfil(
            id: id, nombre: nombre, puestos: puestos, zona: texto(datos["zona"]),
            punto: Coordenada(
                // Si falta la ubicación, usa el Obelisco.
                latitud: numero(datos["latitud"]) ?? Coordenada.inicial.latitud,
                longitud: numero(datos["longitud"]) ?? Coordenada.inicial.longitud
            ),
            // Si faltan los demás datos, usa valores por defecto.
            radioKm: Int(numero(datos["radioKm"]) ?? 5.0),
            appMapas: AppMapas(rawValue: texto(datos["appMapas"])) ?? .sistema,
            presentacion: texto(datos["presentacion"]),
            codigo: texto(datos["codigo"]),
            usuario: texto(datos["usuario"]),
            // Solo importa si es tester; si no, queda vacío (igual que un perfil nuevo).
            tester: (datos["tester"] as? Bool) == true ? true : nil,
            amigos: amigos(datos["amigos"])
        )
    }

    // Amigos, o nil si no tiene. Antes eran una lista de ids sin nombre; ahora, id -> nombre.
    private static func amigos(_ valor: Any?) -> [String: String]? {
        var amigos: [String: String] = [:]
        if let mapa = valor as? [String: Any] {
            for (id, nombre) in mapa { amigos[id] = texto(nombre) }
        } else if let lista = valor as? [Any] {
            for elemento in lista { if let id = elemento as? String { amigos[id] = "" } }
        }
        return amigos.isEmpty ? nil : amigos
    }

    static func datos(_ torneo: Torneo) -> [String: Any] {
        // Cada partido del fixture, por su id. Los goles van solo si ya se jugó.
        var fixture: [String: Any] = [:]
        for partido in torneo.partidos {
            var datos: [String: Any] = ["ronda": partido.ronda, "local": partido.local, "visitante": partido.visitante]
            if let gl = partido.golesLocal, let gv = partido.golesVisitante {
                datos["golesLocal"] = gl
                datos["golesVisitante"] = gv
            }
            fixture[partido.id] = datos
        }
        let base: [String: Any] = [
            "nombre": torneo.nombre, "formato": torneo.formato.rawValue, "zona": torneo.zona,
            "latitud": torneo.lugar.aproximada.latitud, "longitud": torneo.lugar.aproximada.longitud,
            "fecha": torneo.fecha.timeIntervalSince1970,
            "organizadorId": torneo.organizadorId, "organizadorNombre": torneo.organizadorNombre,
            "maxEquipos": torneo.maxEquipos, "estado": torneo.estado.rawValue, "partidos": fixture
        ]
        var datos = base
        if torneo.tipo != .abierto { datos["tipo"] = torneo.tipo.rawValue }
        return datos
    }

    static func torneo(_ id: String, _ datos: [String: Any]) -> Torneo? {
        guard let formato = Formato(rawValue: Int(numero(datos["formato"]) ?? 0.0)),
              let fecha = numero(datos["fecha"]),
              let organizadorId = datos["organizadorId"] as? String,
              let estado = EstadoTorneo(rawValue: texto(datos["estado"])) else { return nil }
        var partidos: [PartidoTorneo] = []
        if let fixture = datos["partidos"] as? [String: Any] {
            for (clave, valor) in fixture {
                guard let p = valor as? [String: Any] else { continue }
                var partido = PartidoTorneo(id: clave, ronda: Int(numero(p["ronda"]) ?? 0.0), local: texto(p["local"]), visitante: texto(p["visitante"]))
                if let gl = numero(p["golesLocal"]), let gv = numero(p["golesVisitante"]) {
                    partido.golesLocal = Int(gl)
                    partido.golesVisitante = Int(gv)
                }
                partidos.append(partido)
            }
        }
        // Ordena por fecha y después por id.
        partidos.sort { a, b in a.ronda != b.ronda ? a.ronda < b.ronda : a.id < b.id }
        var torneo = Torneo(
            id: id, nombre: texto(datos["nombre"]), formato: formato, zona: texto(datos["zona"]),
            lugar: Coordenada(latitud: numero(datos["latitud"]) ?? Coordenada.inicial.latitud, longitud: numero(datos["longitud"]) ?? Coordenada.inicial.longitud),
            fecha: Date(timeIntervalSince1970: fecha), organizadorId: organizadorId, organizadorNombre: texto(datos["organizadorNombre"]),
            maxEquipos: Int(numero(datos["maxEquipos"]) ?? 8.0), estado: estado, partidos: partidos
        )
        torneo.tipo = TipoPartido(rawValue: texto(datos["tipo"])) ?? .abierto
        return torneo
    }

    static func equipo(_ id: String, torneoId: String, _ datos: [String: Any]) -> Equipo? {
        guard let nombre = datos["nombre"] as? String else { return nil }
        return Equipo(id: id, torneoId: torneoId, nombre: nombre)
    }

    static func datos(_ inscripto: Inscripto) -> [String: Any] {
        return ["nombre": inscripto.nombre, "equipo": inscripto.equipo]
    }

    static func inscripto(_ id: String, torneoId: String, _ datos: [String: Any]) -> Inscripto? {
        guard let nombre = datos["nombre"] as? String else { return nil }
        return Inscripto(id: id, torneoId: torneoId, nombre: nombre, equipo: texto(datos["equipo"]))
    }

    static func datos(_ partido: Partido) -> [String: Any] {
        // Pasa la lista de cupos a un diccionario: "ala" -> 2.
        var cupos: [String: Any] = [:]
        for cupo in partido.cupos { cupos[cupo.posicion.rawValue] = cupo.cantidad }
        var datos: [String: Any] = [
            "formato": partido.formato.rawValue, "direccion": partido.direccion, "zona": partido.zona,
            "latitud": partido.lugar.latitud, "longitud": partido.lugar.longitud,
            // La fecha se guarda como segundos desde 1970: un número igual en iOS y Android.
            "fecha": partido.fecha.timeIntervalSince1970,
            "organizadorId": partido.organizadorId, "organizadorNombre": partido.organizadorNombre,
            "cupos": cupos, "aceptados": partido.aceptados, "cancelado": partido.cancelado,
            "precio": partido.precio, "nota": partido.nota,
            "puestoOrganizador": partido.puestoOrganizador, "privado": partido.privado,
            "vsId": partido.vsId, "equipo": partido.equipo, "grupoId": partido.grupoId,
            "reservados": partido.reservados, "invitados": partido.invitados,
            "nivel": partido.nivel.rawValue, "tipo": partido.tipo.rawValue,
            "alias": partido.alias, "esperaAutomatica": partido.esperaAutomatica, "fijo": partido.fijo
        ]
        // Solo se guarda si es gratis: así los partidos de siempre quedan igual.
        if partido.gratis { datos["gratis"] = true }
        if partido.pagoJugador > 0 { datos["pagoJugador"] = partido.pagoJugador }
        // Repetición del fijo: solo se guarda si no es la de siempre (todas las semanas, sin fin).
        if partido.fijo && partido.cadaDias != 7 { datos["cadaDias"] = partido.cadaDias }
        if partido.fijo && partido.vecesFijo > 0 { datos["vecesFijo"] = partido.vecesFijo }
        if !partido.visibles.isEmpty { datos["visibles"] = partido.visibles }
        return datos
    }

    static func partido(_ id: String, _ datos: [String: Any]) -> Partido? {
        // Si falta alguno de estos datos, descarta el partido.
        guard let formato = Formato(rawValue: Int(numero(datos["formato"]) ?? 0.0)),
              let latitud = numero(datos["latitud"]), let longitud = numero(datos["longitud"]),
              let fecha = numero(datos["fecha"]),
              let organizadorId = datos["organizadorId"] as? String,
              let cantidades = datos["cupos"] as? [String: Any] else { return nil }
        // Reconstruye la lista de cupos.
        var cupos: [Cupo] = []
        // Recorre todos los puestos posibles.
        for posicion in Posicion.allCases {
            let cantidad = Int(numero(cantidades[posicion.rawValue]) ?? 0.0)
            if cantidad > 0 { cupos.append(Cupo(posicion: posicion, cantidad: cantidad)) }
        }
        // Reconstruye quién juega y de qué.
        var aceptados: [String: String] = [:]
        if let mapa = datos["aceptados"] as? [String: Any] {
            for (jugador, posicion) in mapa { aceptados[jugador] = texto(posicion) }
        }
        var partido = Partido(
            id: id, formato: formato, direccion: texto(datos["direccion"]), zona: texto(datos["zona"]),
            lugar: Coordenada(latitud: latitud, longitud: longitud), fecha: Date(timeIntervalSince1970: fecha),
            organizadorId: organizadorId, organizadorNombre: texto(datos["organizadorNombre"]),
            cupos: cupos, aceptados: aceptados, cancelado: datos["cancelado"] as? Bool ?? false,
            precio: Int(numero(datos["precio"]) ?? 0.0), nota: texto(datos["nota"]),
            puestoOrganizador: texto(datos["puestoOrganizador"]), privado: datos["privado"] as? Bool ?? false,
            vsId: texto(datos["vsId"]), equipo: texto(datos["equipo"]), grupoId: texto(datos["grupoId"]),
            confirmados: marcas(datos["confirmados"]), pagaron: marcas(datos["pagaron"]), equipos: numeros(datos["equipos"]),
            reservados: textos(datos["reservados"]), invitados: textos(datos["invitados"]),
            // Los partidos de antes no tienen nivel ni tipo: quedan como los más comunes.
            nivel: Nivel(rawValue: texto(datos["nivel"])) ?? .intermedio,
            tipo: TipoPartido(rawValue: texto(datos["tipo"])) ?? .abierto,
            alias: texto(datos["alias"]), gratis: datos["gratis"] as? Bool ?? false, esperaAutomatica: datos["esperaAutomatica"] as? Bool ?? false,
            fijo: datos["fijo"] as? Bool ?? false, urgente: numero(datos["urgente"]) ?? 0.0,
            pagoJugador: Int(numero(datos["pagoJugador"]) ?? 0.0),
            cadaDias: Int(numero(datos["cadaDias"]) ?? 7.0), vecesFijo: Int(numero(datos["vecesFijo"]) ?? 0.0)
        )
        partido.llegaron = marcas(datos["llegaron"])
        let crudos: [Any] = datos["visibles"] as? [Any] ?? []
        partido.visibles = crudos.compactMap { $0 as? String }
        return partido
    }

    /// Un mapa id -> texto.
    private static func textos(_ valor: Any?) -> [String: String] {
        var lista: [String: String] = [:]
        if let mapa = valor as? [String: Any] {
            for (id, t) in mapa { lista[id] = texto(t) }
        }
        return lista
    }

    /// Un mapa id -> sí, sin los que no.
    private static func marcas(_ valor: Any?) -> [String: Bool] {
        var lista: [String: Bool] = [:]
        if let mapa = valor as? [String: Any] {
            for (id, marca) in mapa where marca as? Bool == true { lista[id] = true }
        }
        return lista
    }

    /// Un mapa id -> número.
    private static func numeros(_ valor: Any?) -> [String: Int] {
        var lista: [String: Int] = [:]
        if let mapa = valor as? [String: Any] {
            for (id, n) in mapa { if let numero = numero(n) { lista[id] = Int(numero) } }
        }
        return lista
    }

    static func datos(_ grupo: Grupo) -> [String: Any] {
        return ["nombre": grupo.nombre, "duenoId": grupo.duenoId, "miembros": grupo.miembros, "ids": Array(grupo.miembros.keys).sorted(),
                "invitados": grupo.invitados, "invitadosIds": Array(grupo.invitados.keys).sorted()]
    }

    static func grupo(_ id: String, _ datos: [String: Any]) -> Grupo? {
        guard let dueno = datos["duenoId"] as? String else { return nil }
        var miembros: [String: String] = [:]
        if let mapa = datos["miembros"] as? [String: Any] {
            for (persona, nombre) in mapa { miembros[persona] = texto(nombre) }
        }
        var invitados: [String: String] = [:]
        if let mapa = datos["invitados"] as? [String: Any] {
            for (persona, nombre) in mapa { invitados[persona] = texto(nombre) }
        }
        var g = Grupo(id: id, nombre: texto(datos["nombre"]), duenoId: dueno, miembros: miembros, invitados: invitados)
        g.codigo = texto(datos["codigo"])
        return g
    }

    static func datos(_ r: Resultado) -> [String: Any] {
        return ["golesA": r.golesA, "golesB": r.golesB, "goles": r.goles, "comentario": r.comentario, "version": r.version]
    }

    static func resultado(_ partidoId: String, _ datos: [String: Any]) -> Resultado? {
        guard let a = numero(datos["golesA"]), let b = numero(datos["golesB"]) else { return nil }
        return Resultado(partidoId: partidoId, golesA: Int(a), golesB: Int(b), goles: numeros(datos["goles"]), comentario: texto(datos["comentario"]), version: Int(numero(datos["version"]) ?? 1.0))
    }

    /// Lee un número desde fuera de Fichas.
    static func numeroPublico(_ valor: Any?) -> Double? { numero(valor) }

    static func datos(_ calificacion: Calificacion) -> [String: Any] {
        var datos: [String: Any] = [
            "partidoId": calificacion.partidoId, "votante": calificacion.votante, "elegido": calificacion.elegido,
            "fecha": calificacion.fecha.timeIntervalSince1970
        ]
        for aspecto in Aspecto.allCases { datos[aspecto.rawValue] = calificacion.medios[aspecto.rawValue] ?? 10 }
        if !calificacion.etiquetas.isEmpty { datos["etiquetas"] = calificacion.etiquetas }
        return datos
    }

    static func notas(_ datos: [String: Any]) -> Notas {
        var promedios: [String: Double] = [:]
        for aspecto in Aspecto.allCases {
            if let valor = numero(datos[aspecto.rawValue]) { promedios[aspecto.rawValue] = valor }
        }
        var etiquetas: [String: Int] = [:]
        if let crudas = datos["etiquetas"] as? [String: Any] {
            for (clave, valor) in crudas { etiquetas[clave] = Int(numero(valor) ?? 0.0) }
        }
        return Notas(promedios: promedios, cantidad: Int(numero(datos["cantidad"]) ?? 0.0), etiquetas: etiquetas)
    }

    static func datos(_ voto: Voto) -> [String: Any] {
        return ["partidoId": voto.partidoId, "votante": voto.votante, "elegido": voto.elegido]
    }

    static func voto(_ datos: [String: Any]) -> Voto? {
        guard let partidoId = datos["partidoId"] as? String, let votante = datos["votante"] as? String, let elegido = datos["elegido"] as? String else { return nil }
        return Voto(partidoId: partidoId, votante: votante, elegido: elegido)
    }

    // Los pedidos y los mensajes siguen la misma idea: uno convierte de ida y otro de vuelta.
    static func datos(_ solicitud: Solicitud) -> [String: Any] {
        var datos: [String: Any] = [
            "partidoId": solicitud.partidoId, "organizadorId": solicitud.organizadorId,
            "jugadorId": solicitud.jugadorId, "jugadorNombre": solicitud.jugadorNombre,
            "posicion": solicitud.posicion.rawValue, "estado": solicitud.estado.rawValue
        ]
        // Solo se guarda si es alquiler.
        if solicitud.alquilado { datos["alquilado"] = true }
        if solicitud.alquilado && !solicitud.aliasCobro.isEmpty { datos["aliasCobro"] = solicitud.aliasCobro }
        return datos
    }

    static func solicitud(_ id: String, _ datos: [String: Any]) -> Solicitud? {
        guard let partidoId = datos["partidoId"] as? String,
              let organizadorId = datos["organizadorId"] as? String,
              let jugadorId = datos["jugadorId"] as? String,
              let posicion = Posicion(rawValue: texto(datos["posicion"])),
              let estado = EstadoSolicitud(rawValue: texto(datos["estado"])) else { return nil }
        return Solicitud(id: id, partidoId: partidoId, organizadorId: organizadorId, jugadorId: jugadorId, jugadorNombre: texto(datos["jugadorNombre"]), posicion: posicion, estado: estado, alquilado: datos["alquilado"] as? Bool ?? false, aliasCobro: texto(datos["aliasCobro"]))
    }

    static func datos(_ falta: Falta) -> [String: Any] {
        return ["partidoId": falta.partidoId, "jugadorId": falta.jugadorId, "tipo": falta.tipo.rawValue, "fecha": falta.fecha.timeIntervalSince1970]
    }

    static func falta(_ datos: [String: Any]) -> Falta? {
        guard let partidoId = datos["partidoId"] as? String, let jugadorId = datos["jugadorId"] as? String,
              let tipo = TipoFalta(rawValue: texto(datos["tipo"])), let fecha = numero(datos["fecha"]) else { return nil }
        return Falta(partidoId: partidoId, jugadorId: jugadorId, tipo: tipo, fecha: Date(timeIntervalSince1970: fecha))
    }

    static func datos(_ invitacion: Invitacion) -> [String: Any] {
        return ["equipo": invitacion.equipo, "jugador": invitacion.jugador, "nombreEquipo": invitacion.nombreEquipo]
    }

    static func datos(_ r: ResultadoCapitan) -> [String: Any] {
        ["partidoId": r.partidoId, "equipo": r.equipo, "golesLocal": r.golesLocal, "golesVisitante": r.golesVisitante]
    }

    static func resultadoCapitan(torneoId: String, _ datos: [String: Any]) -> ResultadoCapitan? {
        guard let partidoId = datos["partidoId"] as? String, let equipo = datos["equipo"] as? String,
              let gl = numero(datos["golesLocal"]), let gv = numero(datos["golesVisitante"]) else { return nil }
        return ResultadoCapitan(torneoId: torneoId, partidoId: partidoId, equipo: equipo, golesLocal: Int(gl), golesVisitante: Int(gv))
    }

    static func invitacion(_ id: String, torneoId: String, _ datos: [String: Any]) -> Invitacion? {
        guard let equipo = datos["equipo"] as? String, let jugador = datos["jugador"] as? String else { return nil }
        return Invitacion(torneoId: torneoId, equipo: equipo, jugador: jugador, nombreEquipo: texto(datos["nombreEquipo"]))
    }

    static func datos(_ idea: Idea) -> [String: Any] {
        return [
            "autorId": idea.autorId, "autorNombre": idea.autorNombre, "tipo": idea.tipo.rawValue,
            "texto": idea.texto, "fecha": idea.fecha.timeIntervalSince1970, "votos": idea.votos
        ]
    }

    static func datosCancha(_ datos: [String: Any]) -> DatosCancha? {
        guard let actualizado = numero(datos["actualizado"]) else { return nil }
        let telefono = texto(datos["telefono"])
        let precio = Int(numero(datos["precioHora"]) ?? 0.0)
        guard telefono.count <= 15, precio >= 0, !telefono.isEmpty || precio > 0 else { return nil }
        return DatosCancha(telefono: telefono, precioHora: precio, actualizado: Date(timeIntervalSince1970: actualizado))
    }

    static func patrocinio(_ id: String, _ datos: [String: Any]) -> Patrocinio? {
        guard let latitud = numero(datos["latitud"]), let longitud = numero(datos["longitud"]), let hasta = numero(datos["hasta"]) else { return nil }
        let nombre = texto(datos["nombre"])
        let enlace = texto(datos["enlace"])
        // Sin nombre o con un enlace que no es https, no se muestra.
        guard !nombre.isEmpty, enlace.isEmpty || enlace.hasPrefix("https://") else { return nil }
        return Patrocinio(id: id, nombre: String(nombre.prefix(40)), texto: String(texto(datos["texto"]).prefix(80)), direccion: String(texto(datos["direccion"]).prefix(100)),
                          lugar: Coordenada(latitud: latitud, longitud: longitud), alcanceKm: numero(datos["alcanceKm"]) ?? 10.0,
                          enlace: enlace, hasta: Date(timeIntervalSince1970: hasta))
    }

    static func idea(_ id: String, _ datos: [String: Any]) -> Idea? {
        guard let autorId = datos["autorId"] as? String, let fecha = numero(datos["fecha"]) else { return nil }
        let votos: [String] = (datos["votos"] as? [Any])?.compactMap { $0 as? String } ?? [String]()
        return Idea(id: id, autorId: autorId, autorNombre: texto(datos["autorNombre"]), tipo: TipoIdea(rawValue: texto(datos["tipo"])) ?? .idea, texto: texto(datos["texto"]), fecha: Date(timeIntervalSince1970: fecha), votos: votos)
    }

    static func datos(_ mensaje: Mensaje) -> [String: Any] {
        return [
            "autorId": mensaje.autorId, "autorNombre": mensaje.autorNombre,
            "texto": mensaje.texto, "fecha": mensaje.fecha.timeIntervalSince1970
        ]
    }

    static func filaRanking(_ id: String, _ datos: [String: Any]) -> FilaRanking? {
        guard let puntos = numero(datos["puntos"]) else { return nil }
        var f = FilaRanking(id: id, nombre: texto(datos["nombre"]), zona: texto(datos["zona"]), puntos: Int(puntos))
        f.jugados = Int(numero(datos["jugados"]) ?? 0.0)
        f.ganados = Int(numero(datos["ganados"]) ?? 0.0)
        f.empatados = Int(numero(datos["empatados"]) ?? 0.0)
        f.perdidos = Int(numero(datos["perdidos"]) ?? 0.0)
        return f
    }

    static func encuesta(_ id: String, grupoId: String, _ datos: [String: Any]) -> Encuesta? {
        guard let autorId = datos["autorId"] as? String, let fecha = numero(datos["fecha"]), let opciones = datos["opciones"] as? [String] else { return nil }
        var votos: [String: Int] = [:]
        if let mapa = datos["votos"] as? [String: Any] {
            for (k, v) in mapa { if let n = numero(v) { votos[k] = Int(n) } }
        }
        var e = Encuesta(id: id, grupoId: grupoId, autorId: autorId, autorNombre: texto(datos["autorNombre"]), pregunta: texto(datos["pregunta"]), opciones: opciones, fecha: Date(timeIntervalSince1970: fecha))
        e.votos = votos
        e.cerrada = datos["cerrada"] as? Bool ?? false
        if let lista = datos["horarios"] as? [Any] {
            e.horarios = lista.compactMap { numero($0) }.map { Date(timeIntervalSince1970: $0) }
        }
        return e
    }

    static func actividad(_ id: String, _ d: [String: Any]) -> Actividad? {
        guard let autorId = d["autorId"] as? String, let fecha = numero(d["fecha"]), let tipo = d["tipo"] as? String, Actividad.tipos.contains(tipo) else { return nil }
        var a = Actividad(id: id, autorId: autorId, autorNombre: texto(d["autorNombre"]), tipo: tipo, texto: texto(d["texto"]), partidoId: texto(d["partidoId"]), fecha: Date(timeIntervalSince1970: fecha))
        if let mapa = d["reacciones"] as? [String: Any] {
            for (k, v) in mapa { if let e = v as? String, Mensaje.emojis.contains(e) { a.reacciones[k] = e } }
        }
        return a
    }

    static func datos(_ e: Encuesta) -> [String: Any] {
        var d: [String: Any] = ["autorId": e.autorId, "autorNombre": e.autorNombre, "pregunta": e.pregunta, "opciones": e.opciones, "votos": [String: Any](), "fecha": e.fecha.timeIntervalSince1970]
        if !e.horarios.isEmpty { d["horarios"] = e.horarios.map { $0.timeIntervalSince1970 } }
        return d
    }

    static func mensaje(_ id: String, partidoId: String, _ datos: [String: Any]) -> Mensaje? {
        guard let autorId = datos["autorId"] as? String, let fecha = numero(datos["fecha"]) else { return nil }
        var mensaje = Mensaje(id: id, partidoId: partidoId, autorId: autorId, autorNombre: texto(datos["autorNombre"]), texto: texto(datos["texto"]), fecha: Date(timeIntervalSince1970: fecha))
        if let mapa = datos["reacciones"] as? [String: Any] {
            var reacciones: [String: String] = [:]
            for (k, v) in mapa { if let e = v as? String, Mensaje.emojis.contains(e) { reacciones[k] = e } }
            mensaje.reacciones = reacciones
        }
        return mensaje
    }

    // Lee un texto, o vacío si no hay.
    private static func texto(_ valor: Any?) -> String {
        return valor as? String ?? ""
    }

    /// En Android, Firestore devuelve los enteros como Int64 y los decimales como Double.
    private static func numero(_ valor: Any?) -> Double? {
        // Prueba los tres tipos de número posibles.
        if let decimal = valor as? Double { return decimal }
        if let largo = valor as? Int64 { return Double(largo) }
        if let entero = valor as? Int { return Double(entero) }
        return nil
    }
}
