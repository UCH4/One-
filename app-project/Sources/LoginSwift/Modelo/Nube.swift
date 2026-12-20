import Foundation
#if SKIP
// Firebase para Android, traducido por Skip.
import SkipFirebaseCore
import SkipFirebaseAuth
import SkipFirebaseFirestore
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
    case misPedidos([Solicitud])
    case pedidosRecibidos([Solicitud])
    case mensajes(String, [Mensaje])
    case jugador(Jugador)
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
    case respuesta(Solicitud)
    case mensaje(Mensaje)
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
    // Función a la que se le avisan las novedades. La pone la Tienda.
    private var avisar: (Novedad) -> Void = { _ in }

    init(uid: String) {
        self.uid = uid
    }

    /// Falso si falta el archivo de configuración de Firebase: la app usa datos de prueba.
    static var disponible: Bool { FirebaseApp.app() != nil }

    nonisolated static func configurar() {
        #if SKIP
        // Android lee google-services.json al arrancar.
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
    private var partidos: CollectionReference { base.collection("one_partidos") }
    private var solicitudes: CollectionReference { base.collection("one_solicitudes") }

    // Los mensajes están guardados adentro de cada partido.
    private func mensajes(_ partidoId: String) -> CollectionReference {
        partidos.document(partidoId).collection("mensajes")
    }

    // MARK: Leer

    // Empieza a escuchar los cambios en vivo.
    func conectar(_ avisar: @escaping (Novedad) -> Void) {
        self.avisar = avisar
        // 86400 segundos son un día: no trae partidos más viejos.
        let ayer: Double = Date().timeIntervalSince1970 - 86400.0
        // Partidos. compactMap convierte cada documento y descarta los que están mal.
        // Esta escucha también avisa si hay conexión.
        escuchar(partidos.whereField("fecha", isGreaterThan: ayer), conConexion: true) { .partidos($0.compactMap { Fichas.partido($0.id, $0.datos) }) }
        // Pedidos que hice yo.
        escuchar(solicitudes.whereField("jugadorId", isEqualTo: uid), conConexion: false) { .misPedidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
        // Pedidos para mis partidos.
        escuchar(solicitudes.whereField("organizadorId", isEqualTo: uid), conConexion: false) { .pedidosRecibidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
    }

    // Deja de escuchar todo, al cerrar la sesión.
    func desconectar() {
        for escucha in escuchas { escucha.remove() }
        for escucha in chats.values { escucha.remove() }
        escuchas = []
        chats = [:]
        misChats = []
        avisar = { _ in }
    }

    // Abre una conexión y la guarda en la lista.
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
                    avisar(.jugador(Jugador(id: id, nombre: perfil.nombre, puestos: perfil.puestos, zona: perfil.zona, presentacion: perfil.presentacion)))
                }
            } catch {
                logger.error("No se pudo leer el perfil de un jugador: \(error)")
            }
        }
    }

    /// nil si la cuenta todavía no tiene perfil.
    func traerPerfil() async throws -> Perfil? {
        let documento = try await perfiles.document(uid).getDocument()
        guard let datos = documento.data() else { return nil }
        return Fichas.perfil(uid, datos)
    }

    // MARK: Escribir

    // setData crea el documento, o lo reemplaza si ya existía.
    func guardarPerfil(_ perfil: Perfil) async throws {
        try await perfiles.document(uid).setData(Fichas.datos(perfil))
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
        for solicitud in mios where solicitud.estado != .rechazada {
            try await escribir(.baja(solicitud))
        }
        // 4. El perfil, y recién después los pedidos rechazados: las reglas no dejan borrarlos a quien sigue usando la app.
        try await perfiles.document(uid).delete()
        for solicitud in mios where solicitud.estado == .rechazada {
            try await solicitudes.document(solicitud.id).delete()
        }
    }

    // Guarda un cambio. Si Firestore lo rechaza, muestra un aviso.
    func enviar(_ cambio: Cambio) {
        Task { @MainActor in
            do {
                try await escribir(cambio)
            } catch {
                logger.error("Firestore rechazó un cambio: \(error)")
                avisar(.problema("Revisá tu conexión y probá de nuevo."))
            }
        }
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
            "radioKm": perfil.radioKm, "appMapas": perfil.appMapas.rawValue, "presentacion": perfil.presentacion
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
            presentacion: texto(datos["presentacion"])
        )
    }

    static func datos(_ partido: Partido) -> [String: Any] {
        // Pasa la lista de cupos a un diccionario: "ala" -> 2.
        var cupos: [String: Any] = [:]
        for cupo in partido.cupos { cupos[cupo.posicion.rawValue] = cupo.cantidad }
        return [
            "formato": partido.formato.rawValue, "direccion": partido.direccion, "zona": partido.zona,
            "latitud": partido.lugar.latitud, "longitud": partido.lugar.longitud,
            // La fecha se guarda como segundos desde 1970: un número igual en iOS y Android.
            "fecha": partido.fecha.timeIntervalSince1970,
            "organizadorId": partido.organizadorId, "organizadorNombre": partido.organizadorNombre,
            "cupos": cupos, "aceptados": partido.aceptados, "cancelado": partido.cancelado
        ]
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
        return Partido(
            id: id, formato: formato, direccion: texto(datos["direccion"]), zona: texto(datos["zona"]),
            lugar: Coordenada(latitud: latitud, longitud: longitud), fecha: Date(timeIntervalSince1970: fecha),
            organizadorId: organizadorId, organizadorNombre: texto(datos["organizadorNombre"]),
            cupos: cupos, aceptados: aceptados, cancelado: datos["cancelado"] as? Bool ?? false
        )
    }

    // Los pedidos y los mensajes siguen la misma idea: uno convierte de ida y otro de vuelta.
    static func datos(_ solicitud: Solicitud) -> [String: Any] {
        return [
            "partidoId": solicitud.partidoId, "organizadorId": solicitud.organizadorId,
            "jugadorId": solicitud.jugadorId, "jugadorNombre": solicitud.jugadorNombre,
            "posicion": solicitud.posicion.rawValue, "estado": solicitud.estado.rawValue
        ]
    }

    static func solicitud(_ id: String, _ datos: [String: Any]) -> Solicitud? {
        guard let partidoId = datos["partidoId"] as? String,
              let organizadorId = datos["organizadorId"] as? String,
              let jugadorId = datos["jugadorId"] as? String,
              let posicion = Posicion(rawValue: texto(datos["posicion"])),
              let estado = EstadoSolicitud(rawValue: texto(datos["estado"])) else { return nil }
        return Solicitud(id: id, partidoId: partidoId, organizadorId: organizadorId, jugadorId: jugadorId, jugadorNombre: texto(datos["jugadorNombre"]), posicion: posicion, estado: estado)
    }

    static func datos(_ mensaje: Mensaje) -> [String: Any] {
        return [
            "autorId": mensaje.autorId, "autorNombre": mensaje.autorNombre,
            "texto": mensaje.texto, "fecha": mensaje.fecha.timeIntervalSince1970
        ]
    }

    static func mensaje(_ id: String, partidoId: String, _ datos: [String: Any]) -> Mensaje? {
        guard let autorId = datos["autorId"] as? String, let fecha = numero(datos["fecha"]) else { return nil }
        return Mensaje(id: id, partidoId: partidoId, autorId: autorId, autorNombre: texto(datos["autorNombre"]), texto: texto(datos["texto"]), fecha: Date(timeIntervalSince1970: fecha))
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
