import Foundation
#if SKIP
import SkipFirebaseCore
import SkipFirebaseAuth
import SkipFirebaseFirestore
#else
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
#endif

/// Algo que cambió en Firebase y hay que mostrar.
enum Novedad {
    case partidos([Partido])
    case misPedidos([Solicitud])
    case pedidosRecibidos([Solicitud])
    case mensajes(String, [Mensaje])
    case jugador(Jugador)
    case problema(String)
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
    let uid: String
    private var escuchas: [ListenerRegistration] = []
    private var chats: [String: ListenerRegistration] = [:]
    private var misChats: [String] = []
    private var intentos: [String: Int] = [:]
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
        guard Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil else { return }
        FirebaseApp.configure()
        #endif
    }

    private var base: Firestore { Firestore.firestore() }
    private var perfiles: CollectionReference { base.collection("one_perfiles") }
    private var partidos: CollectionReference { base.collection("one_partidos") }
    private var solicitudes: CollectionReference { base.collection("one_solicitudes") }

    private func mensajes(_ partidoId: String) -> CollectionReference {
        partidos.document(partidoId).collection("mensajes")
    }

    // MARK: Leer

    func conectar(_ avisar: @escaping (Novedad) -> Void) {
        self.avisar = avisar
        let ayer: Double = Date().timeIntervalSince1970 - 86400.0
        escuchar(partidos.whereField("fecha", isGreaterThan: ayer)) { .partidos($0.compactMap { Fichas.partido($0.id, $0.datos) }) }
        escuchar(solicitudes.whereField("jugadorId", isEqualTo: uid)) { .misPedidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
        escuchar(solicitudes.whereField("organizadorId", isEqualTo: uid)) { .pedidosRecibidos($0.compactMap { Fichas.solicitud($0.id, $0.datos) }) }
    }

    func desconectar() {
        for escucha in escuchas { escucha.remove() }
        for escucha in chats.values { escucha.remove() }
        escuchas = []
        chats = [:]
        misChats = []
        avisar = { _ in }
    }

    private func escuchar(_ consulta: Query, _ convertir: @escaping ([Ficha]) -> Novedad) {
        escuchas.append(registrar(consulta, convertir) {
            self.avisar(.problema("No se pudieron cargar los datos. Cerrá la app y volvé a abrirla."))
        })
    }

    private func registrar(_ consulta: Query, _ convertir: @escaping ([Ficha]) -> Novedad, alCortarse: @escaping () -> Void) -> ListenerRegistration {
        return consulta.addSnapshotListener { (foto: QuerySnapshot?, error: Error?) in
            if let error {
                // Firebase no reintenta una escucha rechazada: queda cortada para siempre.
                logger.error("Se cortó una escucha de Firestore: \(error)")
                Task { @MainActor in alCortarse() }
                return
            }
            guard let foto else { return }
            let fichas: [Ficha] = foto.documents.map { Ficha(id: $0.documentID, datos: $0.data()) }
            Task { @MainActor in self.avisar(convertir(fichas)) }
        }
    }

    /// Escucha los chats en los que participo y deja los demás.
    func seguirChats(_ ids: [String]) {
        misChats = ids
        for id in Array(chats.keys) where !ids.contains(id) {
            chats[id]?.remove()
            chats[id] = nil
        }
        for id in ids where chats[id] == nil {
            escucharChat(id)
        }
    }

    private func escucharChat(_ id: String) {
        chats[id] = registrar(mensajes(id), { .mensajes(id, $0.compactMap { Fichas.mensaje($0.id, partidoId: id, $0.datos) }) }) {
            self.reintentarChat(id)
        }
    }

    /// Un partido recién creado aparece acá antes de llegar al servidor, que por eso rechaza el chat. Hay que insistir.
    private func reintentarChat(_ id: String) {
        chats[id] = nil
        let intento = (intentos[id] ?? 0) + 1
        intentos[id] = intento
        guard intento <= 5 else { return }
        Task { @MainActor in
            let espera: Double = Double(intento) * 1_000_000_000.0
            try? await Task.sleep(nanoseconds: UInt64(espera))
            if misChats.contains(id) && chats[id] == nil { escucharChat(id) }
        }
    }

    func traerJugador(_ id: String) {
        Task { @MainActor in
            do {
                let documento = try await perfiles.document(id).getDocument()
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

    func guardarPerfil(_ perfil: Perfil) async throws {
        try await perfiles.document(uid).setData(Fichas.datos(perfil))
    }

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

    private func escribir(_ cambio: Cambio) async throws {
        switch cambio {
        case .perfil(let perfil):
            try await guardarPerfil(perfil)
        case .partido(let partido):
            try await partidos.document(partido.id).setData(Fichas.datos(partido))
        case .cancelacion(let id):
            try await partidos.document(id).updateData(["cancelado": true])
        case .pedido(let solicitud):
            try await solicitudes.document(solicitud.id).setData(Fichas.datos(solicitud))
        case .baja(let solicitud):
            // Las dos escrituras van juntas: se guardan ambas o ninguna.
            let lote = base.batch()
            lote.deleteDocument(solicitudes.document(solicitud.id))
            if solicitud.estado == .aceptada {
                lote.updateData(["aceptados.\(uid)": FieldValue.delete()], forDocument: partidos.document(solicitud.partidoId))
            }
            try await lote.commit()
        case .respuesta(let solicitud):
            let lote = base.batch()
            lote.updateData(["estado": solicitud.estado.rawValue], forDocument: solicitudes.document(solicitud.id))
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
    let id: String
    let datos: [String: Any]
}

/// Pasa los modelos a documentos de Firestore y al revés. Devuelve nil si al documento le falta algo.
enum Fichas {
    static func datos(_ perfil: Perfil) -> [String: Any] {
        return [
            "nombre": perfil.nombre, "puestos": perfil.puestos, "zona": perfil.zona,
            "latitud": perfil.punto.aproximada.latitud, "longitud": perfil.punto.aproximada.longitud,
            "radioKm": perfil.radioKm, "appMapas": perfil.appMapas.rawValue, "presentacion": perfil.presentacion
        ]
    }

    static func perfil(_ id: String, _ datos: [String: Any]) -> Perfil? {
        guard let nombre = datos["nombre"] as? String else { return nil }
        var puestos: [String: String] = [:]
        if let mapa = datos["puestos"] as? [String: Any] {
            for (formato, posicion) in mapa { puestos[formato] = texto(posicion) }
        } else if let unica = Posicion(rawValue: texto(datos["posicion"])) {
            puestos = Puestos.desde(unica)
        }
        return Perfil(
            id: id, nombre: nombre, puestos: puestos, zona: texto(datos["zona"]),
            punto: Coordenada(
                latitud: numero(datos["latitud"]) ?? Coordenada.inicial.latitud,
                longitud: numero(datos["longitud"]) ?? Coordenada.inicial.longitud
            ),
            radioKm: Int(numero(datos["radioKm"]) ?? 5.0),
            appMapas: AppMapas(rawValue: texto(datos["appMapas"])) ?? .sistema,
            presentacion: texto(datos["presentacion"])
        )
    }

    static func datos(_ partido: Partido) -> [String: Any] {
        var cupos: [String: Any] = [:]
        for cupo in partido.cupos { cupos[cupo.posicion.rawValue] = cupo.cantidad }
        return [
            "formato": partido.formato.rawValue, "direccion": partido.direccion, "zona": partido.zona,
            "latitud": partido.lugar.latitud, "longitud": partido.lugar.longitud,
            "fecha": partido.fecha.timeIntervalSince1970,
            "organizadorId": partido.organizadorId, "organizadorNombre": partido.organizadorNombre,
            "cupos": cupos, "aceptados": partido.aceptados, "cancelado": partido.cancelado
        ]
    }

    static func partido(_ id: String, _ datos: [String: Any]) -> Partido? {
        guard let formato = Formato(rawValue: Int(numero(datos["formato"]) ?? 0.0)),
              let latitud = numero(datos["latitud"]), let longitud = numero(datos["longitud"]),
              let fecha = numero(datos["fecha"]),
              let organizadorId = datos["organizadorId"] as? String,
              let cantidades = datos["cupos"] as? [String: Any] else { return nil }
        var cupos: [Cupo] = []
        for posicion in Posicion.allCases {
            let cantidad = Int(numero(cantidades[posicion.rawValue]) ?? 0.0)
            if cantidad > 0 { cupos.append(Cupo(posicion: posicion, cantidad: cantidad)) }
        }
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

    private static func texto(_ valor: Any?) -> String {
        return valor as? String ?? ""
    }

    /// En Android, Firestore devuelve los enteros como Int64 y los decimales como Double.
    private static func numero(_ valor: Any?) -> Double? {
        if let decimal = valor as? Double { return decimal }
        if let largo = valor as? Int64 { return Double(largo) }
        if let entero = valor as? Int { return Double(entero) }
        return nil
    }
}
