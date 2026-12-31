import Foundation
import Observation

/// Estado y reglas de la app. Las pantallas solo hablan con esta clase.
@MainActor @Observable final class Tienda {
    // @Observable (arriba): cuando cambia un dato, se redibujan las pantallas que lo usan.
    // Todos los datos. Solo la Tienda los puede cambiar.
    private(set) var datos: Datos
    // Filtros del mapa.
    var filtros: Filtros
    /// Último problema para mostrar, o vacío.
    var aviso: String = ""
    /// Sin internet se puede mirar lo último que se cargó, pero no cambiar nada.
    private(set) var sinConexion: Bool = false
    // Se perdió la conexión hace un instante y todavía puede volver.
    private var esperandoConexion: Bool = false

    // Guardado en el teléfono, para el modo de prueba.
    private let almacen: Almacen?
    // Guardado en Firebase, con cuenta. Se usa uno de los dos.
    private let nube: Nube?
    // Jugadores cuyo perfil ya se pidió. Set no acepta repetidos.
    private var jugadoresPedidos: Set<String> = []
    // Torneos, y los equipos e inscriptos de cada uno (id del torneo -> lista).
    // Partidos que llegan por cada escucha: "recientes", "organizo" y "juego". Se juntan en datos.partidos.
    private var partidosPorFuente: [String: [Partido]] = [:]
    // Invitaciones a equipos por torneo: las que recibí y las que mandé.
    private(set) var invitacionesRecibidas: [String: [Invitacion]] = [:]
    private(set) var invitacionesEnviadas: [String: [Invitacion]] = [:]
    // Resultados que cargaron los capitanes: id del torneo -> lista.
    private(set) var resultadosPorTorneo: [String: [ResultadoCapitan]] = [:]
    // Chats de torneo: id del torneo -> mensajes.
    private(set) var mensajesPorTorneo: [String: [Mensaje]] = [:]
    // Chats privados: id del amigo -> mensajes.
    private(set) var mensajesPorAmigo: [String: [Mensaje]] = [:]
    // Mis grupos fijos y sus chats.
    private(set) var grupos: [Grupo] = []
    /// Grupos a los que me invitaron: acepto o rechazo.
    private(set) var gruposInvitado: [Grupo] = []
    /// Gente que me quiere agregar de amigo: acepto o rechazo.
    private(set) var solicitudesAmistad: [Persona] = []
    private(set) var mensajesPorGrupo: [String: [Mensaje]] = [:]
    private(set) var encuestasPorGrupo: [String: [Encuesta]] = [:]
    // Votos a la figura de cada partido.
    private(set) var votosPorPartido: [String: [Voto]] = [:]
    // Cuántas veces me votaron figura (nil hasta que se carga).
    private(set) var misVotosFigura: Int? = nil
    // Calificaciones: a quiénes ya califiqué en cada partido, y los promedios de cada jugador.
    private(set) var calificadosPorPartido: [String: Set<String>] = [:]
    private(set) var notasPorJugador: [String: Notas] = [:]
    // Resultados cargados de los partidos jugados.
    private(set) var resultados: [String: ResultadoCargado] = [:]
    // Código de amigo que llegó por un enlace de invitación, para agregarlo al entrar.
    var codigoPendiente: String = ""
    // Resultado de agregar con un enlace, para mostrarlo.
    var resultadoEnlace: String = ""
    // Ideas y quejas de los testers.
    private(set) var ideas: [Idea] = []
    private(set) var patrocinios: [Patrocinio] = []
    /// Teléfono y precio de las canchas, por id de datos (spec 015).
    private(set) var datosCanchas: [String: DatosCancha] = [:]
    /// Cuándo cambié mi foto: así se ve la nueva y no la guardada. 0 si no la cambié en esta sesión.
    /// Cuándo cambié mi foto por última vez: va en la dirección para no ver una vieja. Queda guardado en el teléfono.
    var versionFoto: Double = UserDefaults.standard.double(forKey: "one_version_foto") {
        didSet { UserDefaults.standard.set(versionFoto, forKey: "one_version_foto") }
    }
    /// El último partido que creé, para ofrecer compartirlo.
    private(set) var ultimoCreado: Partido? = nil
    // Patrocinios ya contados como vistos en esta sesión.
    private var patrociniosVistos: Set<String> = []
    // Reputación de cada jugador que se consultó.
    private(set) var reputaciones: [String: Reputacion] = [:]
    // Faltas marcadas en cada partido mío que ya se jugó.
    private(set) var faltasPorPartido: [String: [Falta]] = [:]
    // Sin cuenta, las faltas quedan en el teléfono.
    private(set) var faltasLocales: [Falta] = []
    /// Hasta cuándo leí cada chat: id -> segundos desde 1970. Se guarda en el teléfono.
    private var leidos: [String: Double] = Tienda.leerLeidos()
    /// Cómo era cada partido donde juego la última vez que lo miré: id -> "fecha|cancha".
    private var vistos: [String: String] = Tienda.leerVistos()
    // Pronóstico por partido, para no pedirlo dos veces.
    private(set) var climas: [String: Clima] = [:]
    private(set) var torneos: [Torneo] = []
    private(set) var equiposPorTorneo: [String: [Equipo]] = [:]
    private(set) var inscriptosPorTorneo: [String: [Inscripto]] = [:]
    // Ranking de partidos jugados. Se carga al abrirlo.
    private(set) var ranking: [Puntaje] = []
    /// Equipo de la semana de mi municipio (sale de los mismos datos que el ranking).
    private(set) var equipoSemana: [Puntaje] = []
    private(set) var cargandoRanking: Bool = false
    /// Gente sin la app que se anotó por el link en mis partidos.
    private(set) var anotadosWeb: [AnotadoWeb] = []
    /// Partidos en los que ya pedí ayuda a los de la zona, mientras el servidor lo anota en el partido.
    private(set) var urgentesPedidos: Set<String> = []

    // true si usa Firebase.
    var conCuenta: Bool { nube != nil }
    /// Mira los partidos sin cuenta: puede ver, pero para sumarse tiene que crear la cuenta.
    private(set) var esVisitante: Bool = false
    /// Latitud de la franja de partidos que se escucha (ver Nube.escucharZona).
    private var latitudEscuchada: Double = 0.0
    /// El mapa ya se centró en el GPS desde que se abrió la app (se hace una sola vez).
    var centroEnGPS: Bool = false

    /// Modo de prueba, con los datos en el teléfono.
    init(almacen: Almacen) {
        self.almacen = almacen
        self.nube = nil
        // Lo guardado o, si no hay nada, los datos de ejemplo.
        let iniciales = almacen.cargar() ?? DatosDePrueba.crear()
        self.datos = iniciales
        self.filtros = Filtros()
    }

    /// Con cuenta: los datos llegan de Firebase y se actualizan solos.
    init(nube: Nube, perfil: Perfil) {
        self.almacen = nil
        self.nube = nube
        // Empieza vacía: los datos llegan enseguida.
        self.datos = Datos(perfil: perfil, partidos: [], solicitudes: [], mensajes: [], jugadores: [])
        self.filtros = Filtros()
        self.latitudEscuchada = perfil.punto.latitud
        // Escucha las novedades. weak self evita que los objetos queden en memoria para siempre.
        nube.conectar(centro: perfil.punto, radioKm: perfil.radioKm) { [weak self] novedad in self?.recibir(novedad) }
        // Durante la beta, cada cuenta queda marcada como tester fundador.
        if Tester.betaAbierta && perfil.tester != true {
            datos.perfil.tester = true
            nube.enviar(.perfil(datos.perfil))
        }
        // Avisos push de este teléfono (por ahora, solo Android) y, si lo activó, los de "falta uno cerca".
        Task { @MainActor in
            await nube.registrarNotificaciones()
            self.actualizarCerca()
            self.actualizarAlertas()
        }
        // Los perfiles de antes no tienen código de amigo: se les crea uno.
        if perfil.codigo.isEmpty {
            datos.perfil.codigo = Tienda.nuevoCodigo()
            nube.enviar(.perfil(datos.perfil))
        }
        // El código se anota aparte para encontrarlo sin poder listar a todos. Si ya era de otro, se cambia.
        Task { @MainActor in
            for _ in 0..<5 {
                if await nube.reservarCodigo(self.perfil.codigo) { return }
                self.datos.perfil.codigo = Tienda.nuevoCodigo()
                self.guardar(.perfil(self.datos.perfil))
            }
        }
        // Ni usuario único: se les propone uno a partir del nombre (después lo pueden cambiar).
        if perfil.usuario.isEmpty {
            Task { @MainActor in
                for _ in 0..<5 {
                    let propuesta = Usuario.propuesta(self.perfil.nombre)
                    if await nube.reservarUsuario(propuesta, anterior: "") {
                        self.datos.perfil.usuario = propuesta
                        self.guardar(.perfil(self.datos.perfil))
                        return
                    }
                }
            }
        }
    }

    /// Sin cuenta: solo escucha los partidos públicos de la zona. No guarda nada.
    init(visitante nube: Nube, perfil: Perfil) {
        self.almacen = nil
        self.nube = nube
        self.datos = Datos(perfil: perfil, partidos: [], solicitudes: [], mensajes: [], jugadores: [])
        self.filtros = Filtros()
        self.esVisitante = true
        self.latitudEscuchada = perfil.punto.latitud
        nube.conectarVisitante(centro: perfil.punto, radioKm: perfil.radioKm) { [weak self] novedad in self?.recibir(novedad) }
    }

    // nube? hace algo solo si hay una nube.
    /// Este teléfono deja de recibir avisos de la cuenta.
    func olvidarTelefono() async {
        await nube?.olvidarTelefono()
        await olvidarCerca()
    }

    func desconectar() {
        nube?.desconectar()
    }

    // Recibe cada novedad de Firebase y actualiza los datos.
    func recibir(_ novedad: Novedad) {
        let yo = perfil.id
        switch novedad {
        // Reemplaza los partidos y escucha los chats que correspondan.
        case .partidos(let partidos):
            juntarPartidos("recientes", partidos)
        case .propios(let fuente, let partidos):
            juntarPartidos(fuente, partidos)
            if fuente == "organizo" { actualizarVisibles(partidos) }
        // Cambia mis pedidos y deja los de los demás.
        case .misPedidos(let pedidos):
            datos.solicitudes = datos.solicitudes.filter { $0.jugadorId != yo } + pedidos
        // Al revés: cambia los que me hicieron a mí.
        case .pedidosRecibidos(let pedidos):
            datos.solicitudes = datos.solicitudes.filter { $0.jugadorId == yo } + pedidos
            // Trae el perfil de cada jugador que todavía no se pidió.
            traerJugadores()
        // Reemplaza los mensajes de ese partido.
        case .mensajes(let partidoId, let mensajes):
            datos.mensajes = datos.mensajes.filter { $0.partidoId != partidoId } + mensajes
        // Reemplaza o agrega al jugador.
        case .jugador(let jugador):
            datos.jugadores = datos.jugadores.filter { $0.id != jugador.id } + [jugador]
        // Guarda el problema para mostrar el cartel.
        case .problema(let texto):
            aviso = texto
        case .conexion(let hay):
            if hay { cambiarConexion(true) } else { esperarConexion() }
        case .torneos(let lista):
            torneos = lista
        case .equipos(let torneoId, let lista):
            equiposPorTorneo[torneoId] = lista
        case .inscriptos(let torneoId, let lista):
            inscriptosPorTorneo[torneoId] = lista
        case .meAgregaron(let personas):
            meAgregaron(personas)
        case .invitaciones(let torneoId, let recibidas, let lista):
            if recibidas { invitacionesRecibidas[torneoId] = lista } else { invitacionesEnviadas[torneoId] = lista }
        case .resultadosCapitanes(let torneoId, let lista):
            resultadosPorTorneo[torneoId] = lista
            aplicarResultadosCoincidentes(torneoId)
        case .mensajesTorneo(let torneoId, let mensajes):
            mensajesPorTorneo[torneoId] = mensajes
        case .mensajesAmigo(let amigoId, let mensajes):
            mensajesPorAmigo[amigoId] = mensajes
        case .grupos(let lista):
            grupos = lista.sorted { $0.nombre < $1.nombre }
        case .gruposInvitado(let lista):
            gruposInvitado = lista.filter { !bloqueado($0.duenoId) }.sorted { $0.nombre < $1.nombre }
        case .mensajesGrupo(let grupoId, let mensajes):
            mensajesPorGrupo[grupoId] = mensajes
        case .encuestas(let grupoId, let lista):
            encuestasPorGrupo[grupoId] = lista
        case .ideas(let lista):
            ideas = lista
        case .patrocinios(let lista):
            patrocinios = lista
        case .anotadosWeb(let lista):
            anotadosWeb = lista
        }
    }

    /// Junta los partidos de todas las escuchas, sin repetir, y sigue los chats que correspondan.
    private func juntarPartidos(_ fuente: String, _ partidos: [Partido]) {
        partidosPorFuente[fuente] = partidos
        var porId: [String: Partido] = [:]
        for lista in partidosPorFuente.values {
            for partido in lista { porId[partido.id] = partido }
        }
        datos.partidos = Array(porId.values)
        nube?.seguirChats(conChat.map { $0.id })
        recordarPartidos()
        agendarRecordatorios()
    }

    // Pide los perfiles que faltan de quienes quieren sumarse.
    private func traerJugadores() {
        for pedido in datos.solicitudes where pedido.jugadorId != perfil.id && !jugadoresPedidos.contains(pedido.jugadorId) {
            jugadoresPedidos.insert(pedido.jugadorId)
            nube?.traerJugador(pedido.jugadorId)
        }
    }

    // MARK: Conexión

    /// Al abrir la app, Firebase muestra primero la copia guardada: espera 3 segundos antes de darla por cortada.
    private func esperarConexion() {
        guard !sinConexion, !esperandoConexion else { return }
        esperandoConexion = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            // Si volvió mientras tanto, esperandoConexion ya es false.
            if esperandoConexion { cambiarConexion(false) }
        }
    }

    func cambiarConexion(_ hay: Bool) {
        esperandoConexion = false
        let volvio = hay && sinConexion
        sinConexion = !hay
        if volvio {
            // Vuelve a pedir los perfiles que no se pudieron traer.
            jugadoresPedidos = Set(datos.jugadores.map { $0.id })
            traerJugadores()
        }
    }

    /// Sin este control, Firebase guardaría el cambio y lo mandaría más tarde, cuando el lugar quizás ya se ocupó.
    private func puedeCambiar() -> Bool {
        if esVisitante {
            aviso = "Para eso necesitás una cuenta. Tocá \"Crear cuenta\" arriba: es gratis y tarda un minuto."
            return false
        }
        if sinConexion { aviso = "Necesitás internet para hacer esto. Mientras tanto podés ver tus partidos y chats." }
        return !sinConexion
    }

    // Atajo para no escribir datos.perfil.
    var perfil: Perfil { datos.perfil }

    // MARK: Consultas

    // first(where:) devuelve el primero que cumple, o nil.
    func partido(_ id: String) -> Partido? {
        datos.partidos.first(where: { $0.id == id }) ?? sueltos.first(where: { $0.id == id })
    }

    // Partidos abiertos desde un enlace que no están en la zona que se escucha.
    private(set) var sueltos: [Partido] = []
    // Partido de un enlace que llegó (por WhatsApp); RaizView lo abre.
    var partidoPendiente: String = ""
    /// Código de un link de grupo que llegó: se entra apenas se puede.
    var grupoPendiente: String = ""
    /// Grupo para abrir (desde el widget: votación abierta).
    var grupoAbrir: String = ""

    /// El link para invitar al grupo. Si todavía no tiene código, lo crea (solo el dueño).
    func linkGrupo(_ grupoId: String) async -> String? {
        guard let g = grupo(grupoId), esDueno(g), let nube else { return nil }
        if !g.codigo.isEmpty { return "https://uchalabs.pages.dev/g/\(g.codigo)" }
        let codigo = Grupo.nuevoCodigo()
        guard await nube.ponerCodigoGrupo(grupoId, codigo) else {
            aviso = "No se pudo crear el link. Probá de nuevo."
            return nil
        }
        if let i = grupos.firstIndex(where: { $0.id == grupoId }) { grupos[i].codigo = codigo }
        return "https://uchalabs.pages.dev/g/\(codigo)"
    }

    /// Cambia el código: el link viejo deja de servir.
    /// Trae teléfono y precio de las canchas que se están mirando.
    func cargarDatosCanchas(_ lista: [Cancha]) async {
        guard let nube else { return }
        let ids = lista.map { Canchas.idDatos($0.nombre) }
        let nuevos = await nube.datosCanchas(ids)
        for (id, datos) in nuevos { datosCanchas[id] = datos }
    }

    /// Carga o corrige teléfono y precio. Devuelve true si se guardó.
    func guardarDatosCancha(_ cancha: Cancha, telefono: String, precio: Int) async -> Bool {
        guard let nube, !esVisitante else {
            aviso = "Entrá con tu cuenta para cargar datos."
            return false
        }
        let numero = telefono.isEmpty ? "" : Canchas.limpiarTelefono(telefono)
        if !telefono.isEmpty && numero.isEmpty {
            aviso = "El teléfono no parece válido. Poné el código de área, por ejemplo 11 5555 4444."
            return false
        }
        guard !numero.isEmpty || precio > 0, precio <= 1000000 else {
            aviso = "Cargá el teléfono o el precio."
            return false
        }
        let id = Canchas.idDatos(cancha.nombre)
        guard !id.isEmpty else { return false }
        guard await nube.guardarDatosCancha(id: id, nombre: cancha.nombre, telefono: numero, precioHora: precio) else {
            aviso = "No se guardó. Cada uno puede cargar datos de una cancha una vez por semana."
            return false
        }
        datosCanchas[id] = DatosCancha(telefono: numero, precioHora: precio, actualizado: Date())
        aviso = "¡Gracias! Ya lo ven todos."
        return true
    }

    func cambiarLinkGrupo(_ grupoId: String) async -> String? {
        guard let g = grupo(grupoId), esDueno(g), let nube else { return nil }
        let codigo = Grupo.nuevoCodigo()
        guard await nube.ponerCodigoGrupo(grupoId, codigo) else {
            aviso = "No se pudo cambiar el link. Probá de nuevo."
            return nil
        }
        if let i = grupos.firstIndex(where: { $0.id == grupoId }) { grupos[i].codigo = codigo }
        aviso = "Listo: el link viejo ya no sirve."
        return "https://uchalabs.pages.dev/g/\(codigo)"
    }

    /// Entra al grupo del link pendiente. Devuelve el id para abrirlo.
    func usarGrupoPendiente() async -> String? {
        let codigo = grupoPendiente
        guard !codigo.isEmpty, let nube, !esVisitante else { return nil }
        grupoPendiente = ""
        let r = await nube.unirseGrupo(codigo)
        if !r.error.isEmpty {
            aviso = r.error
            return nil
        }
        aviso = "¡Listo! Ya estás en el grupo."
        return r.grupoId
    }

    static let paginaPartido = "https://uchalabs.pages.dev/p/"
    /// Términos y privacidad, que piden las tiendas.
    static let terminos = "https://uchalabs.pages.dev/terminos"
    static let privacidad = "https://uchalabs.pages.dev/privacidad"

    /// "https://.../p/ID" o "onefutbol://partido/ID" -> ID.
    static func partidoDeEnlace(_ enlace: String) -> String? {
        let partes = enlace.split(separator: "/").map { String($0) }
        guard let i = partes.lastIndex(where: { $0 == "p" || $0 == "partido" }), i + 1 < partes.count else { return nil }
        let id = partes[i + 1].split(separator: "?").first.map { String($0) } ?? ""
        // Solo letras sin acentos, números, guiones: así es un id de Firestore o un UUID.
        let permitidos = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_"
        guard !id.isEmpty, id.count <= 160 else { return nil }
        for letra in id where !permitidos.contains(letra) { return nil }
        return id
    }

    /// Trae el partido del enlace si no lo tengo. Devuelve su id si se puede abrir.
    func usarPartidoPendiente() async -> String? {
        let id = partidoPendiente
        guard !id.isEmpty else { return nil }
        partidoPendiente = ""
        if partido(id) == nil, let nube {
            guard let traido = try? await nube.traerPartido(id) else {
                aviso = "No pudimos abrir ese partido. Puede ser privado o que lo hayan borrado."
                return nil
            }
            sueltos.append(traido)
        }
        return partido(id) == nil ? nil : id
    }

    func solicitud(_ id: String) -> Solicitud? {
        datos.solicitudes.first(where: { $0.id == id })
    }

    func jugador(_ id: String) -> Jugador? {
        datos.jugadores.first(where: { $0.id == id })
    }

    // Lo organizo yo.
    func esMio(_ partido: Partido) -> Bool {
        partido.organizadorId == perfil.id
    }

    // Mi pedido para ese partido, si hice uno.
    func miSolicitud(_ partidoId: String) -> Solicitud? {
        datos.solicitudes.first(where: { $0.partidoId == partidoId && $0.jugadorId == perfil.id })
    }

    // Pedidos de un partido en un estado, como los pendientes.
    func solicitudes(_ partidoId: String, estado: EstadoSolicitud) -> [Solicitud] {
        datos.solicitudes.filter { $0.partidoId == partidoId && $0.estado == estado && !(estado == .pendiente && bloqueado($0.jugadorId)) }
    }

    // Cuántos lugares quedan en un puesto.
    func libres(_ partido: Partido, _ posicion: Posicion) -> Int {
        // reduce va sumando: total de lugares pedidos.
        let pedidos = partido.cupos.filter { $0.posicion == posicion }.reduce(0) { $0 + $1.cantidad }
        // Cuántos ya están ocupados.
        let ocupados = partido.aceptados.values.filter { $0 == posicion.rawValue }.count
        // Los amigos reservados que todavía no confirmaron también ocupan su lugar.
        let guardados = partido.reservados.filter { $0.value == posicion.rawValue && partido.aceptados[$0.key] == nil }.count
        // max evita un número negativo.
        return max(0, pedidos - ocupados - guardados)
    }

    // Puestos donde todavía falta alguien.
    func posicionesLibres(_ partido: Partido) -> [Posicion] {
        partido.cupos.map { $0.posicion }.filter { libres(partido, $0) > 0 }
    }

    // Lugares libres en total.
    /// Para el widget: mi próximo partido (nil si no tengo, o sin cuenta).
    var resumenWidget: ResumenWidget? {
        guard !esVisitante else { return nil }
        let yo = perfil.id
        var proximo: ResumenWidget? = nil
        if let p = ResumenWidget.elegir(datos.partidos, yo: yo) {
            var r = ResumenWidget(id: p.id, fecha: p.fecha, cancha: p.direccion, libres: lugaresLibres(p))
            r.total = p.cupos.reduce(0) { $0 + $1.cantidad }
            r.falta = titulo(p)
            r.clima = ResumenWidget.textoClima(climas[p.id])
            r.esMio = esMio(p)
            proximo = r
        }
        var despues: ResumenWidget? = nil
        if let p = ResumenWidget.recienJugado(datos.partidos, yo: yo) {
            var r = ResumenWidget(modo: "despues", id: p.id, fecha: p.fecha, cancha: p.direccion, libres: 0)
            r.cabecera = "🏁 Terminó · \(p.direccion)"
            r.grande = "¿Cómo salió?"
            r.detalle = "Cargá el resultado y votá la figura"
            despues = r
        }
        var abiertas: [(grupoId: String, grupo: String, encuesta: Encuesta)] = []
        for g in grupos {
            for e in encuestasPorGrupo[g.id] ?? [] { abiertas.append((grupoId: g.id, grupo: g.nombre, encuesta: e)) }
        }
        let votacion = ResumenWidget.votacion(abiertas, yo: yo)
        let ajenos = datos.partidos.filter { $0.organizadorId != yo && $0.aceptados[yo] == nil }
        let cerca = ResumenWidget.cerca(ajenos.map { (partido: $0, km: distancia($0), libres: lugaresLibres($0)) }.filter { $0.km <= Double(max(perfil.radioKm, 1)) })
        return ResumenWidget.decidir(proximo: proximo, despues: despues, votacion: votacion, cerca: cerca, racha: ResumenWidget.racha(estadisticas), muestra: widgetMuestra)
    }

    /// Qué muestra el widget: "auto", "racha" o "cerca" (spec 019).
    var widgetMuestra: String = UserDefaults.standard.string(forKey: "one_widget_muestra") ?? "auto" {
        didSet { UserDefaults.standard.set(widgetMuestra, forKey: "one_widget_muestra") }
    }

    /// Cambia cuando cambia algo del widget (para saber cuándo actualizarlo).
    var claveWidget: String {
        guard let r = resumenWidget else { return "" }
        return [r.modo, r.id, "\(r.fecha.timeIntervalSince1970)", r.cancha, "\(r.libres)", "\(r.total)", r.falta, r.clima, "\(r.esMio)", r.cabecera, r.grande, r.detalle, r.opciones.joined(separator: ","), r.votos.map { "\($0)" }.joined(separator: ",")].joined(separator: "|")
    }

    func lugaresLibres(_ partido: Partido) -> Int {
        partido.cupos.reduce(0) { $0 + libres(partido, $1.posicion) }
    }

    // Título según lo que falta: "Falta arquero" o "Faltan 3 jugadores".
    func titulo(_ partido: Partido) -> String {
        let posiciones = posicionesLibres(partido)
        guard let primera = posiciones.first else { return "Equipo completo" }
        if posiciones.count == 1 && libres(partido, primera) == 1 {
            return "Falta \(primera.nombre.lowercased())"
        }
        return "Faltan \(lugaresLibres(partido)) jugadores"
    }

    // Partidos que creé y siguen en pie.
    var creados: [Partido] {
        ordenar(datos.partidos.filter { esMio($0) && !$0.cancelado && reciente($0) })
    }

    /// Los partidos viejos quedan para el chat, pero no en las listas: hasta un día después.
    private func reciente(_ partido: Partido) -> Bool {
        partido.fecha > Date().addingTimeInterval(-86400.0)
    }

    // Partidos a los que me sumé o pedí entrar.
    var unidos: [Partido] {
        // Mis pedidos en un diccionario: buscar cada partido en toda la lista de pedidos era lento con muchos.
        var mios: [String: Solicitud] = [:]
        for solicitud in datos.solicitudes where solicitud.jugadorId == perfil.id { mios[solicitud.partidoId] = solicitud }
        return ordenar(datos.partidos.filter { partido in
            guard reciente(partido), let solicitud = mios[partido.id] else { return false }
            return solicitud.estado != .rechazada
        })
    }

    /// Partidos a los que me sumé y se cancelaron.
    var cancelados: [Partido] {
        unidos.filter { $0.cancelado }
    }

    /// Partidos con chat: los que creé y a los que ya me aceptaron.
    var conChat: [Partido] {
        // El más nuevo primero: los que vienen y después los que ya se jugaron.
        datos.partidos.filter { puedeChatear($0) }.sorted { $0.fecha > $1.fecha }
    }

    // Puedo chatear si no se canceló y soy el organizador o me aceptaron.
    func puedeChatear(_ partido: Partido) -> Bool {
        !partido.cancelado && (esMio(partido) || partido.aceptados[perfil.id] != nil)
    }

    // Pedidos que tengo que responder.
    var pedidosPorResponder: [Solicitud] {
        let mios = creados.map { $0.id }
        // Los de alquiler, primero: son urgencias.
        let pendientes = datos.solicitudes.filter { mios.contains($0.partidoId) && $0.estado == .pendiente && !bloqueado($0.jugadorId) }
        return pendientes.filter { $0.alquilado } + pendientes.filter { !$0.alquilado }
    }

    // Respuestas que me dieron a mí.
    var respuestas: [Solicitud] {
        datos.solicitudes.filter { $0.jugadorId == perfil.id && $0.estado != .pendiente && partido($0.partidoId)?.cancelado == false }
    }

    // Mensajes de un partido, del más viejo al más nuevo.
    func mensajes(_ partidoId: String) -> [Mensaje] {
        // Los de gente bloqueada no se muestran.
        datos.mensajes.filter { $0.partidoId == partidoId && !bloqueado($0.autorId) }.sorted { $0.fecha < $1.fecha }
    }

    // Kilómetros hasta un partido.
    func distancia(_ partido: Partido) -> Double {
        centro.distancia(a: partido.lugar)
    }

    /// Cambia mi foto de perfil. nil si quedó; si no, por qué (por ejemplo, no es apropiada).
    func cambiarFoto(_ datos: Data) async -> String? {
        guard let nube else { return "En la versión de prueba no se pueden subir fotos." }
        let problema = await nube.subirFoto(datos)
        if problema == nil {
            versionFoto = Date().timeIntervalSince1970
            Metricas.evento("foto_subida", [:])
        }
        return problema
    }

    func sacarFoto() async -> String? {
        guard let nube else { return nil }
        let problema = await nube.borrarFoto()
        if problema == nil { versionFoto = Date().timeIntervalSince1970 }
        return problema
    }

    /// La cancha patrocinada más cercana al lugar que se mira, si alguna llega hasta acá.
    /// Directorio de canchas de la zona que se mira.
    var canchas: [Cancha] { Canchas.armar(datos.partidos, patrocinios: patrocinios, centro: centro) }

    func patrocinioCerca(ahora: Date = Date()) -> Patrocinio? {
        let vigentes = patrocinios.filter { $0.hasta > ahora && centro.distancia(a: $0.lugar) <= $0.alcanceKm }
        return vigentes.min(by: { centro.distancia(a: $0.lugar) < centro.distancia(a: $1.lugar) })
    }

    /// Cuenta cuántas personas la vieron y la tocaron: es lo que se le muestra a la cancha.
    func vioPatrocinio(_ patrocinio: Patrocinio) {
        guard !patrociniosVistos.contains(patrocinio.id) else { return }
        patrociniosVistos.insert(patrocinio.id)
        Metricas.evento("patrocinio_visto", ["cancha": patrocinio.id])
    }

    func tocoPatrocinio(_ patrocinio: Patrocinio) {
        Metricas.evento("patrocinio_tocado", ["cancha": patrocinio.id])
    }

    /// Punto desde el que se mira el mapa.
    var centro: Coordenada { filtros.lugar?.punto ?? perfil.punto }

    /// Todo lo que se marca en el mapa, del más cercano al más lejano: los partidos disponibles y los míos.
    func enMapa(ahora: Date = Date()) -> [Partido] {
        // Los partidos en los que participo, futuros y sin cancelar. Se ven siempre, aunque haya filtros.
        let mios = datos.partidos.filter { partido in
            !partido.cancelado && partido.fecha > ahora && participo(partido)
        }
        // Suma los disponibles y ordena por cercanía.
        // La distancia se calcula una vez por partido (antes, dos veces por cada comparación del orden).
        let conDistancia: [(Partido, Double)] = (mios + disponibles(ahora: ahora)).map { ($0, distancia($0)) }
        return conDistancia.sorted { $0.1 < $1.1 }.map { $0.0 }
    }

    /// Para el color en el mapa: 0 si empieza en menos de 3 horas, 1 si es hoy, 2 si es más adelante.
    func cercania(_ partido: Partido, ahora: Date = Date()) -> Int {
        if partido.fecha.timeIntervalSince(ahora) < 3.0 * 3600.0 { return 0 }
        return Calendar.current.isDate(partido.fecha, inSameDayAs: ahora) ? 1 : 2
    }

    /// Partidos que organizo, en los que juego o en los que pedí lugar.
    func participo(_ partido: Partido) -> Bool {
        if esMio(partido) { return true }
        guard let solicitud = miSolicitud(partido.id) else { return false }
        return solicitud.estado != .rechazada
    }

    /// Todavía falta alguien en el puesto que juego en ese formato.
    func faltaMiPuesto(_ partido: Partido) -> Bool {
        guard let puesto = perfil.puesto(partido.formato) else { return false }
        return libres(partido, puesto) > 0
    }

    /// Partidos a los que me puedo sumar, según los filtros.
    func disponibles(ahora: Date = Date()) -> [Partido] {
        ordenar(datos.partidos.filter { partido in
            // && es "y": se tienen que cumplir todas. La primera: no es mío.
            !esMio(partido)
                // No lo organiza alguien que bloqueé.
                && !bloqueado(partido.organizadorId)
                && !partido.cancelado
                // Los privados, solo si quien organiza es mi amigo.
                && (!partido.privado || esAmigo(partido.organizadorId))
                // Los de un grupo, solo si estoy en el grupo.
                && (partido.grupoId.isEmpty || grupos.contains(where: { $0.id == partido.grupoId }))
                // No pedí lugar todavía.
                && miSolicitud(partido.id) == nil
                // No pasó.
                && partido.fecha > ahora
                // Lleno también se ve: te podés anotar de suplente.
                && pasaFiltros(partido, ahora: ahora)
        })
    }

    /// Lo arma un amigo, o ya juega alguno (aceptado o con el lugar guardado).
    func pasaAmigos(_ partido: Partido, _ filtro: FiltroAmigos) -> Bool {
        let arma = esAmigo(partido.organizadorId)
        let juega = partido.aceptados.keys.contains(where: { esAmigo($0) })
            || partido.reservados.keys.contains(where: { esAmigo($0) })
        if filtro == FiltroAmigos.organiza { return arma }
        if filtro == FiltroAmigos.juega { return juega }
        return arma || juega
    }

    // Aplica los filtros elegidos.
    private func pasaFiltros(_ partido: Partido, ahora: Date) -> Bool {
        if let formato = filtros.formato, partido.formato != formato { return false }
        if let nivel = filtros.nivel, partido.nivel != nivel { return false }
        if let tipo = filtros.tipo, partido.tipo != tipo { return false }
        if let amigos = filtros.amigos, !pasaAmigos(partido, amigos) { return false }
        // Los filtros de puesto no se aplican a mis partidos: siempre los veo.
        if !participo(partido) {
            if let posicion = filtros.posicion, libres(partido, posicion) == 0 { return false }
            if filtros.paraMi && !faltaMiPuesto(partido) { return false }
            if filtros.alquiler && partido.pagoJugador == 0 { return false }
        }
        return pasaDia(partido.fecha, ahora: ahora) && pasaFranja(partido.fecha)
    }

    // Filtro de día.
    private func pasaDia(_ fecha: Date, ahora: Date) -> Bool {
        let calendario = Calendar.current
        // Hoy a las 0 horas.
        let hoy = calendario.startOfDay(for: ahora)
        // Fecha a tantos días de hoy.
        func limite(_ dias: Int) -> Date {
            calendario.date(byAdding: .day, value: dias, to: hoy) ?? hoy
        }
        switch filtros.dia {
        case .cualquiera: return true
        case .hoy: return fecha >= hoy && fecha < limite(1)
        case .manana: return fecha >= limite(1) && fecha < limite(2)
        case .semana: return fecha >= hoy && fecha < limite(7)
        }
    }

    // Filtro de horario.
    private func pasaFranja(_ fecha: Date) -> Bool {
        // Saca la hora de la fecha.
        let hora = Calendar.current.component(.hour, from: fecha)
        switch filtros.franja {
        case .cualquiera: return true
        case .manana: return hora < 13
        case .tarde: return hora >= 13 && hora < 19
        case .noche: return hora >= 19
        }
    }

    // Ordena por fecha, el más próximo primero.
    private func ordenar(_ partidos: [Partido]) -> [Partido] {
        partidos.sorted { $0.fecha < $1.fecha }
    }

    // MARK: Acciones

    /// Mira el mapa en otro lugar (nil: mi zona). Si queda lejos de la franja que se escucha, trae los partidos de allá.
    func mirarEn(_ lugar: Lugar?) {
        filtros.lugar = lugar
        let destino = lugar?.punto ?? perfil.punto
        // 0,25 grados son unos 28 km de norte a sur: dentro de eso, ya están cargados.
        if abs(destino.latitud - latitudEscuchada) > 0.25 {
            latitudEscuchada = destino.latitud
            nube?.escucharZona(centro: destino, radioKm: perfil.radioKm)
        }
    }

    // Cambia el formato del filtro. Si el puesto elegido no existe en ese formato, lo saca.
    func filtrarFormato(_ formato: Formato?) {
        filtros.formato = formato
        if let formato, let posicion = filtros.posicion, !formato.posiciones.contains(posicion) { filtros.posicion = nil }
    }

    func guardarPerfil(_ nuevo: Perfil) {
        // Nombre y presentación los ven todos: pasan por el filtro.
        if Moderacion.ofensivo(nuevo.nombre + " " + nuevo.presentacion) {
            aviso = Moderacion.aviso
            return
        }
        let otraZona = nuevo.punto != perfil.punto
        // Si cambió de zona, el mapa vuelve a la nueva.
        if nuevo.punto != perfil.punto { filtros.lugar = nil }
        // Otra zona u otro radio: escucha los partidos de la zona nueva.
        if nuevo.punto != perfil.punto || nuevo.radioKm != perfil.radioKm {
            latitudEscuchada = nuevo.punto.latitud
            nube?.escucharZona(centro: nuevo.punto, radioKm: nuevo.radioKm)
        }
        // Cambia los datos primero, para que se vea al instante...
        datos.perfil = nuevo
        // ...y después los guarda.
        guardar(.perfil(nuevo))
        // Los avisos de "falta uno cerca" pasan a la zona nueva.
        if otraZona { actualizarCerca() }
    }

    // Elige o saca un puesto.
    func tocarPuesto(_ formato: Formato, _ posicion: Posicion) {
        datos.perfil.puestos = Puestos.tocar(perfil.puestos, formato, posicion)
        guardar(.perfil(datos.perfil))
    }

    // Crea un partido y lo publica.
    /// Devuelve false si no se pudo publicar.
    /// semanas: cuántos partidos iguales, uno por semana (1 es solo este).
    /// Lo mismo que revisa el servidor al crear un partido, pero con un mensaje claro. nil si está todo bien.
    static func problemaAlCrear(fecha: Date, cupos: [Cupo], reservados: Int, invitados: Int, semanas: Int, fijo: Bool, ahora: Date = Date()) -> String? {
        if fecha < ahora.addingTimeInterval(-240) { return "Esa hora ya pasó. Elegí una fecha y hora que vengan." }
        let repeticiones = fijo ? 1 : max(1, min(4, semanas))
        let ultima = fecha.addingTimeInterval(Double(repeticiones - 1) * 7.0 * 86400.0)
        if ultima > ahora.addingTimeInterval(365.0 * 86400.0) { return "Se puede armar hasta un año para adelante." }
        if cupos.filter({ $0.cantidad > 0 }).isEmpty { return "Elegí al menos un puesto que falte." }
        if reservados > 22 || invitados > 22 { return "Podés guardar o invitar hasta 22 amigos por partido." }
        return nil
    }

    @discardableResult func crear(formato: Formato, direccion: String, zona: String, lugar: Coordenada, fecha: Date, cupos: [Cupo], precio: Int, nota: String, semanas: Int, puesto: Posicion?, privado: Bool, equipos: [String], grupoId: String, reservados: [String: String], invitados: [String: String], nivel: Nivel, tipo: TipoPartido, alias: String, gratis: Bool = false, esperaAutomatica: Bool, fijo: Bool, cadaDias: Int = 7, vecesFijo: Int = 0) -> Bool {
        guard puedeCambiar() else { return false }
        if let problema = Tienda.problemaAlCrear(fecha: fecha, cupos: cupos, reservados: reservados.count, invitados: invitados.count, semanas: semanas, fijo: fijo) {
            aviso = problema
            return false
        }
        // El alias se copia tal cual para pagar: sin espacios.
        let aliasLimpio = String(alias.replacingOccurrences(of: " ", with: "").prefix(60))
        // Partido vs: dos nombres de equipo. Vacío: partido común.
        let nombres = equipos.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30)) }
        let esVs = nombres.count == 2
        if Moderacion.ofensivo(direccion + " " + nota + " " + nombres.joined(separator: " ")) {
            aviso = Moderacion.aviso
            return false
        }
        // Un partido fijo se crea de a uno: el servidor arma el de cada semana siguiente.
        let repeticiones = fijo && !esVs ? 1 : max(1, min(4, semanas))
        for semana in 0..<repeticiones {
            if esVs {
                // Dos partidos enlazados: yo juego en el primero, si juego.
                let dia = fecha.addingTimeInterval(Double(semana) * 7.0 * 86400.0)
                let ids = [UUID().uuidString, UUID().uuidString]
                for i in 0..<2 {
                    // El rival no me tiene a mí: busca uno más en mi puesto.
                    var buscados = cupos
                    if i == 1, let puesto {
                        if let j = buscados.firstIndex(where: { $0.posicion == puesto }) {
                            buscados[j].cantidad += 1
                        } else {
                            buscados.append(Cupo(posicion: puesto, cantidad: 1))
                        }
                    }
                    let equipo = Partido(
                        id: ids[i], formato: formato, direccion: direccion, zona: zona, lugar: lugar,
                        fecha: dia, organizadorId: perfil.id, organizadorNombre: perfil.nombre,
                        cupos: buscados.filter { $0.cantidad > 0 }, aceptados: [:], cancelado: false,
                        precio: gratis ? 0 : max(0, min(1_000_000, precio)), nota: String(nota.trimmingCharacters(in: .whitespacesAndNewlines).prefix(140)),
                        puestoOrganizador: i == 0 ? (puesto?.rawValue ?? "") : "", privado: privado,
                        vsId: ids[1 - i], equipo: nombres[i].isEmpty ? "Equipo \(i + 1)" : nombres[i], grupoId: grupoId,
                        reservados: i == 0 ? reservados : [:], invitados: i == 0 ? invitados : [:],
                        nivel: nivel, tipo: tipo, alias: gratis ? "" : aliasLimpio, gratis: gratis, esperaAutomatica: esperaAutomatica
                    )
                    datos.partidos.append(equipo)
                    guardar(.partido(equipo))
                    if semana == 0 && i == 0 { ultimoCreado = equipo }
                }
                continue
            }
            // Cada repetición, 7 días después de la anterior.
            let dia = fecha.addingTimeInterval(Double(semana) * 7.0 * 86400.0)
            var partido = Partido(
                // UUID genera un código único.
                id: UUID().uuidString, formato: formato, direccion: direccion, zona: zona, lugar: lugar,
                fecha: dia, organizadorId: perfil.id, organizadorNombre: perfil.nombre,
                // Guarda solo los puestos donde se busca alguien.
                cupos: cupos.filter { $0.cantidad > 0 },
                aceptados: [:], cancelado: false,
                precio: gratis ? 0 : max(0, min(1_000_000, precio)), nota: String(nota.trimmingCharacters(in: .whitespacesAndNewlines).prefix(140)),
                puestoOrganizador: puesto?.rawValue ?? "", privado: privado, grupoId: grupoId,
                reservados: reservados, invitados: invitados,
                nivel: nivel, tipo: tipo, alias: gratis ? "" : aliasLimpio, gratis: gratis, esperaAutomatica: esperaAutomatica, fijo: fijo
            )
            if fijo && !esVs {
                partido.cadaDias = Partido.intervalos.contains(cadaDias) ? cadaDias : 7
                partido.vecesFijo = max(0, min(52, vecesFijo))
            }
            datos.partidos.append(partido)
            guardar(.partido(partido))
            // Al feed de mis amigos: solo partidos abiertos (los privados y de grupo no se cuentan).
            if !privado && grupoId.isEmpty {
                let faltan = partido.cupos.reduce(0) { $0 + $1.cantidad }
                contarActividad("partido", "armó un partido el \(Fechas.dia(dia)) a las \(Fechas.hora(dia)) en \(direccion)\(faltan > 0 ? " (faltan \(faltan))" : "")", partidoId: partido.id)
            }
            if semana == 0 { ultimoCreado = partido }
        }
        Metricas.evento("partido_creado", ["formato": "\(formato.rawValue)", "nivel": nivel.rawValue, "tipo": tipo.rawValue, "vs": esVs ? "si" : "no", "fijo": fijo && !esVs ? "si" : "no"])
        return true
    }

    // Cancela un partido, solo si es mío.
    /// cortarFijo: en un partido fijo, además deja de armarse solo cada semana.
    func cancelar(_ partidoId: String, cortarFijo: Bool = false) {
        guard puedeCambiar() else { return }
        guard let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        if cortarFijo && datos.partidos[indice].fijo {
            datos.partidos[indice].fijo = false
            guardar(.cortarFijo(partidoId))
        }
        // No se borra: quienes se sumaron tienen que ver que se canceló.
        datos.partidos[indice].cancelado = true
        guardar(.cancelacion(partidoId))
        // En un vs se cancelan los dos equipos.
        let rivalId = datos.partidos[indice].vsId
        if let otro = datos.partidos.firstIndex(where: { $0.id == rivalId }), esMio(datos.partidos[otro]), !datos.partidos[otro].cancelado {
            datos.partidos[otro].cancelado = true
            guardar(.cancelacion(rivalId))
        }
    }

    /// El equipo rival de un partido vs, si ya está cargado.
    func rival(_ partido: Partido) -> Partido? {
        partido.esVs ? self.partido(partido.vsId) : nil
    }

    // Pide un lugar. El guard controla que se pueda.
    func pedirLugar(_ partidoId: String, posicion: Posicion, alquilado: Bool = false) {
        guard puedeCambiar() else { return }
        // Si el puesto está lleno, el pedido queda de suplente: el organizador lo acepta si alguien se baja.
        guard let partido = partido(partidoId), !esMio(partido), miSolicitud(partidoId) == nil, partido.cupos.contains(where: { $0.posicion == posicion }) else { return }
        // El id junta partido y jugador: así nadie puede pedir dos veces.
        let solicitud = Solicitud(id: "\(partidoId)_\(perfil.id)", partidoId: partidoId, organizadorId: partido.organizadorId, jugadorId: perfil.id, jugadorNombre: perfil.nombre, posicion: posicion, estado: .pendiente, alquilado: alquilado && partido.pagoJugador > 0,
                                  aliasCobro: alquilado && partido.pagoJugador > 0 ? AliasCobro.guardado : "")
        datos.solicitudes.append(solicitud)
        guardar(.pedido(solicitud))
        Metricas.evento("pidio_lugar", ["suplente": libres(partido, posicion) == 0 ? "si" : "no"])
    }

    // Retira el pedido o se baja del partido.
    /// Cómo me puedo bajar de un partido ahora.
    /// libre: gratis. conFalta: se puede, anotando esa falta. cerrada: ya no.
    enum Baja: Hashable {
        case libre
        case conFalta(TipoFalta)
        case cerrada
    }

    func baja(_ partido: Partido, ahora: Date = Date()) -> Baja {
        // Un pedido que no aceptaron todavía se retira cuando sea.
        if partido.cancelado || miSolicitud(partido.id)?.estado != .aceptada { return .libre }
        let horas = partido.horasParaEmpezar(ahora)
        if horas > Partido.horasGratis { return .libre }
        if horas > Partido.horasPocoAviso { return .conFalta(TipoFalta.aviso24) }
        if horas > Partido.horasAviso { return .conFalta(TipoFalta.aviso12) }
        return horas > Partido.horasCierre ? .conFalta(TipoFalta.tarde) : .cerrada
    }

    func bajarme(_ partidoId: String) {
        guard puedeCambiar() else { return }
        guard let solicitud = miSolicitud(partidoId), solicitud.estado != .rechazada, let partido = partido(partidoId) else { return }
        let modo = baja(partido)
        if modo == .cerrada {
            aviso = "Falta menos de \(Int(Partido.horasCierre)) horas: ya no te podés bajar. Avisale al organizador por el chat."
            return
        }
        // Borra mi pedido.
        datos.solicitudes.removeAll(where: { $0.id == solicitud.id })
        // Libera el lugar.
        if let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }) {
            datos.partidos[indice].aceptados[perfil.id] = nil
        }
        if case .conFalta(let tipo) = modo {
            // La baja con poco aviso queda anotada y baja la reputación, más cuanto más cerca del partido.
            let falta = Falta(partidoId: partidoId, jugadorId: perfil.id, tipo: tipo, fecha: Date())
            if nube == nil { faltasLocales.append(falta) }
            guardar(.bajaTarde(solicitud, falta))
        } else {
            guardar(.baja(solicitud))
        }
    }

    /// Acepta o rechaza un pedido. Devuelve false si ya no quedan lugares en esa posición.
    @discardableResult func responder(_ solicitudId: String, aceptar: Bool) -> Bool {
        guard puedeCambiar() else { return false }
        // Busca el pedido.
        guard let indice = datos.solicitudes.firstIndex(where: { $0.id == solicitudId }) else { return false }
        let solicitud = datos.solicitudes[indice]
        // Solo responde el organizador, y una sola vez.
        guard solicitud.estado == .pendiente, let partido = partido(solicitud.partidoId), esMio(partido) else { return false }
        // No acepta si ya no hay lugar.
        if aceptar && libres(partido, solicitud.posicion) == 0 { return false }
        // Guarda la respuesta.
        datos.solicitudes[indice].estado = aceptar ? .aceptada : .rechazada
        // Si aceptó, lo anota en el partido.
        if aceptar, let lugar = datos.partidos.firstIndex(where: { $0.id == partido.id }) {
            datos.partidos[lugar].aceptados[solicitud.jugadorId] = solicitud.posicion.rawValue
        }
        guardar(.respuesta(datos.solicitudes[indice]))
        return true
    }

    // Manda un mensaje al chat.
    /// Los que juegan y quien organiza todavía no marcó como pagados.
    func deudores(_ partido: Partido) -> [Persona] {
        guard partido.precio > 0, !partido.cancelado else { return [] }
        return jugadoresDe(partido).filter { $0.id != partido.organizadorId && partido.pagaron[$0.id] != true }
    }

    /// Mensaje al chat del partido con los que deben y el alias. Una vez por día por partido.
    func recordarPago(_ partido: Partido) {
        let lista = deudores(partido)
        guard esMio(partido), !lista.isEmpty, !yaRecordado(partido.id, "pago") else { return }
        var texto = "💸 Falta pagar $\(partido.precio): " + lista.map { $0.nombre }.joined(separator: ", ") + "."
        if !partido.alias.isEmpty { texto += " Alias: \(partido.alias)" }
        enviar(texto, a: partido.id)
        anotarRecordado(partido.id, "pago")
    }

    /// Con pronóstico de lluvia, quien organiza pregunta en el chat si se juega igual.
    func preguntarPorLluvia(_ partido: Partido, lluvia: Int) {
        guard esMio(partido), !yaRecordado(partido.id, "lluvia") else { return }
        enviar("🌧️ Dan \(lluvia)% de lluvia para el partido. ¿Jugamos igual? Respondan acá; si se suspende, lo cancelo desde la app y les llega el aviso.", a: partido.id)
        anotarRecordado(partido.id, "lluvia")
    }

    func yaRecordado(_ partidoId: String, _ tipo: String) -> Bool {
        let cuando = UserDefaults.standard.double(forKey: "one_recordado_\(tipo)_\(partidoId)")
        return cuando > 0 && Date().timeIntervalSince1970 - cuando < 86400.0
    }

    private func anotarRecordado(_ partidoId: String, _ tipo: String) {
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "one_recordado_\(tipo)_\(partidoId)")
    }

    func enviar(_ texto: String, a partidoId: String) {
        guard puedeCambiar() else { return }
        // Saca espacios y limita a 500 letras.
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        // No manda mensajes vacíos ni a chats ajenos.
        guard !limpio.isEmpty, let partido = partido(partidoId), puedeChatear(partido) else { return }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        let mensaje = Mensaje(id: UUID().uuidString, partidoId: partidoId, autorId: perfil.id, autorNombre: perfil.nombre, texto: limpio, fecha: Date())
        datos.mensajes.append(mensaje)
        guardar(.mensaje(mensaje))
    }

    // Vuelve a los partidos de ejemplo, sin perder el perfil.
    func restaurarDatosDePrueba() {
        let miPerfil = perfil
        datos = DatosDePrueba.crear()
        datos.perfil = miPerfil
        almacen?.guardar(datos)
    }

    // MARK: Amigos

    func esAmigo(_ id: String) -> Bool { perfil.amigos?[id] != nil }

    /// Mis amigos por nombre.
    var amigos: [Persona] {
        (perfil.amigos ?? [:]).map { Persona(id: $0.key, nombre: $0.value.isEmpty ? "Sin nombre" : $0.value) }.sorted { $0.nombre < $1.nombre }
    }

    /// Agrega o saca a alguien de mis amigos. Se guarda aparte del perfil: solo yo veo mi lista.
    /// Al agregarlo, le llega un aviso y su app me agrega también.
    func alternarAmigo(_ id: String, nombre: String) {
        guard puedeCambiar(), id != perfil.id else { return }
        var lista = perfil.amigos ?? [:]
        if lista[id] != nil {
            lista[id] = nil
        } else {
            // Las reglas aceptan hasta 300.
            guard lista.count < 300 else { return }
            lista[id] = String(nombre.prefix(40))
            nube?.enviar(.amistad(perfil.nombre, id))
        }
        datos.perfil.amigos = lista.isEmpty ? nil : lista
        guardar(.perfil(datos.perfil))
    }

    /// Cambia mi usuario único. Devuelve el texto para mostrar.
    func cambiarUsuario(_ texto: String) async -> String {
        let nuevo = Usuario.limpiar(texto.hasPrefix("@") ? String(texto.dropFirst()) : texto)
        guard Usuario.valido(nuevo) else { return "Usá de 3 a 20 letras, números, punto o guion bajo." }
        if nuevo == perfil.usuario { return "Ya es tu usuario." }
        if Usuario.reservado(nuevo) || Moderacion.ofensivo(nuevo) { return "Ese usuario no se puede usar." }
        guard let nube, !sinConexion else { return "Necesitás internet para cambiarlo." }
        guard await nube.reservarUsuario(nuevo, anterior: perfil.usuario) else { return "@\(nuevo) ya lo tiene otro. Probá con otro." }
        datos.perfil.usuario = nuevo
        guardar(.perfil(datos.perfil))
        return "Listo: ahora sos @\(nuevo)."
    }

    /// Busca el código y agrega a esa persona. Devuelve el texto para mostrar.
    func agregarPorCodigo(_ codigo: String, desdeEnlace: Bool = false) async -> String {
        let limpio = codigo.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !limpio.isEmpty else { return "Escribí el código." }
        if limpio == perfil.codigo { return "Ese es tu código. Pasáselo a tus amigos." }
        guard let nube else { return "Para agregar amigos necesitás una cuenta." }
        guard !sinConexion else { return "Necesitás internet para agregar amigos." }
        do {
            guard let persona = try await nube.buscarCodigo(limpio) else { return "No encontramos a nadie con ese código." }
            if esAmigo(persona.id) { return "\(persona.nombre) ya es tu amigo." }
            if bloqueado(persona.id) { desbloquear(persona.id) }
            // Cuenta nueva que llegó por el link de un amigo: le suma a su logro de Embajador.
            if desdeEnlace && amigos.isEmpty && estadisticas.jugados == 0 { await nube.anotarReferido(por: persona.id) }
            alternarAmigo(persona.id, nombre: persona.nombre)
            return "Listo: le mandamos la solicitud a \(persona.nombre). Cuando acepte, son amigos."
        } catch {
            logger.error("No se pudo buscar el código: \(error)")
            return "No se pudo buscar. Revisá tu conexión."
        }
    }

    /// Quien me agrega me manda una solicitud. Si ya era mi amigo (me aceptó), queda listo;
    /// si no, la acepto o la rechazo yo. Nadie queda de amigo sin que el otro quiera.
    private func meAgregaron(_ personas: [Persona]) {
        var pendientes: [Persona] = []
        for persona in personas {
            if esAmigo(persona.id) || bloqueado(persona.id) {
                // El aviso ya cumplió: se borra.
                nube?.enviar(.amistadVista(persona.id))
            } else {
                pendientes.append(persona)
            }
        }
        solicitudesAmistad = pendientes
    }

    /// Acepto: lo agrego y le aviso, así su app sabe que ya somos amigos.
    func aceptarAmistad(_ persona: Persona) {
        solicitudesAmistad.removeAll(where: { $0.id == persona.id })
        if !esAmigo(persona.id) { alternarAmigo(persona.id, nombre: persona.nombre) }
        nube?.enviar(.amistadVista(persona.id))
    }

    func rechazarAmistad(_ persona: Persona) {
        solicitudesAmistad.removeAll(where: { $0.id == persona.id })
        nube?.enviar(.amistadVista(persona.id))
    }

    /// Código de 6 letras y números, sin los que se confunden (0 y O, 1 e I).
    static func nuevoCodigo() -> String {
        let letras = ["A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "2", "3", "4", "5", "6", "7", "8", "9"]
        var codigo = ""
        for _ in 0..<6 { codigo += letras[Int.random(in: 0..<letras.count)] }
        return codigo
    }

    /// Página de invitación del servidor de avisos (servidor-avisos/src/invitar.js).
    static let paginaInvitacion = "https://uchalabs.pages.dev/amigo/"

    /// Texto para invitar por WhatsApp u otra app.
    var invitacion: String {
        "¡Sumate a One para armar partidos de fútbol! Tocá el enlace para bajar la app y quedar como amigos: \(Tienda.paginaInvitacion)\(perfil.codigo)"
    }

    // MARK: Bloquear y reportar

    func bloqueado(_ id: String) -> Bool { perfil.bloqueados?[id] != nil }

    /// Gente bloqueada, por nombre.
    var bloqueados: [Persona] {
        (perfil.bloqueados ?? [:]).map { Persona(id: $0.key, nombre: $0.value) }.sorted { $0.nombre < $1.nombre }
    }

    /// Deja de ver sus partidos, torneos, mensajes y pedidos, y no puede pedirte lugar.
    func bloquear(_ id: String, nombre: String) {
        guard puedeCambiar(), id != perfil.id else { return }
        var lista = perfil.bloqueados ?? [:]
        // Las reglas aceptan hasta 300.
        guard lista.count < 300 else { return }
        lista[id] = String(nombre.prefix(40))
        datos.perfil.bloqueados = lista
        // Si era amigo, deja de serlo.
        var amigos = perfil.amigos ?? [:]
        amigos[id] = nil
        datos.perfil.amigos = amigos.isEmpty ? nil : amigos
        guardar(.perfil(datos.perfil))
    }

    func desbloquear(_ id: String) {
        guard puedeCambiar() else { return }
        var lista = perfil.bloqueados ?? [:]
        lista[id] = nil
        datos.perfil.bloqueados = lista.isEmpty ? nil : lista
        guardar(.perfil(datos.perfil))
    }

    /// Manda un reporte. Lo revisa quien administra la app.
    func reportar(_ id: String, nombre: String, motivo: MotivoReporte, detalle: String, contexto: String) {
        guard puedeCambiar(), id != perfil.id else { return }
        let reporte = Reporte(
            id: UUID().uuidString, autorId: perfil.id, reportadoId: id, reportadoNombre: String(nombre.prefix(40)),
            motivo: motivo, detalle: String(detalle.trimmingCharacters(in: .whitespacesAndNewlines).prefix(300)),
            contexto: String(contexto.prefix(128)), fecha: Date()
        )
        // Sin cuenta no hay a quién mandarlo.
        if let nube { nube.enviar(.reporte(reporte)) }
    }

    // MARK: Ranking

    /// Con cuenta lo trae de Firebase; en modo de prueba lo calcula con los datos del teléfono.
    /// Hasta cuándo sirve el ranking ya leído.
    private var rankingVigenteHasta: Date? = nil

    func cargarRanking() async {
        guard !cargandoRanking else { return }
        cargandoRanking = true
        if let nube {
            // El ranking cambia poco: se vuelve a leer como mucho cada 10 minutos, no cada vez que se abre la pestaña.
            if let hasta = rankingVigenteHasta, Date() < hasta {
                cargandoRanking = false
                return
            }
            do {
                let traidos = try await nube.traerRanking()
                rankingVigenteHasta = Date().addingTimeInterval(600.0)
                ranking = Ranking.calcular(partidos: traidos.partidos, perfiles: traidos.fichas, noVinieron: traidos.noVinieron)
                equipoSemana = Ranking.semana(partidos: traidos.partidos, perfiles: traidos.fichas, noVinieron: traidos.noVinieron, municipio: Ranking.municipio(perfil.zona))
            } catch {
                logger.error("No se pudo cargar el ranking: \(error)")
                aviso = "No se pudo cargar el ranking. Revisá tu conexión."
            }
        } else {
            let gente = [FichaRanking(id: perfil.id, nombre: perfil.nombre, zona: perfil.zona)] + datos.jugadores.map { FichaRanking(id: $0.id, nombre: $0.nombre, zona: $0.zona) }
            let faltaron = Set(faltasLocales.filter { $0.tipo == .noVino }.map { $0.id })
            ranking = Ranking.calcular(partidos: datos.partidos, perfiles: gente, noVinieron: faltaron)
            equipoSemana = Ranking.semana(partidos: datos.partidos, perfiles: gente, noVinieron: faltaron, municipio: Ranking.municipio(perfil.zona))
        }
        cargandoRanking = false
    }

    /// alcance: 0 general, 1 mi municipio, 2 amigos. posicion nil: todas.
    func rankingFiltrado(alcance: Int, posicion: Posicion?) -> [Puntaje] {
        let miMunicipio = Ranking.municipio(perfil.zona)
        return ranking.filter { fila in
            let pasaAlcance: Bool
            switch alcance {
            case 1: pasaAlcance = fila.municipio == miMunicipio
            case 2: pasaAlcance = fila.id == perfil.id || esAmigo(fila.id)
            default: pasaAlcance = true
            }
            return pasaAlcance && !bloqueado(fila.id) && (posicion == nil || fila.posicion == posicion)
        }
    }

    // MARK: Torneos

    func torneo(_ id: String) -> Torneo? { torneos.first(where: { $0.id == id }) }

    /// Los cancelados solo los ve quien los organizó. Primero los que vienen.
    var torneosVisibles: [Torneo] {
        torneos.filter { ($0.estado != .cancelado || $0.organizadorId == perfil.id) && !bloqueado($0.organizadorId) }.sorted { $0.fecha < $1.fecha }
    }

    #if DEBUG && !SKIP
    /// Para grabar publicidades: dos torneos inventados, uno en semis y otro con campeón.
    /// Resultado del vs de la publicidad: perdimos 2 a 3.
    func cargarRevanchaDemo() {
        grupos = [Grupo(id: "g-pibes", nombre: "Los Pibes", duenoId: "yo", miembros: ["yo": "Juan", "bruno": "Bruno D.", "sofi": "Sofi A.", "nico": "Nico R.", "lucia": "Lucía M."])]
        rankingGrupos = [
            FilaRanking(id: "g-martes", nombre: "Atlético Martes", zona: "Palermo", puntos: 1086, jugados: 6, ganados: 5, empatados: 0, perdidos: 1),
            FilaRanking(id: "g-villa", nombre: "Villa Pelota", zona: "Villa Crespo", puntos: 1047, jugados: 5, ganados: 3, empatados: 1, perdidos: 1),
            FilaRanking(id: "g-pibes", nombre: "Los Pibes", zona: "Palermo", puntos: 1012, jugados: 4, ganados: 2, empatados: 0, perdidos: 2),
            FilaRanking(id: "g-asado", nombre: "Deportivo Asado", zona: "Belgrano", puntos: 978, jugados: 4, ganados: 1, empatados: 1, perdidos: 2),
            FilaRanking(id: "g-jueves", nombre: "Los del Jueves", zona: "Colegiales", puntos: 951, jugados: 3, ganados: 0, empatados: 1, perdidos: 2),
        ]
        resultados["rv1"] = ResultadoCargado(resultado: Resultado(partidoId: "rv1", golesA: 2, golesB: 3, goles: ["yo": 1, "nico": 1], comentario: "", version: 1), validaciones: [])
    }

    /// Modo demo (-demoNovedades): feed de amigos, votación de horario, fotos del partido y jugadores cerca, todo inventado.
    /// Pasos del reel "El grupo indeciso" (solo en modo demo).
    /// Reel "¿Quién juega mañana?": un partido de mañana con todos sin confirmar; van confirmando de a uno.
    func demoVenis(paso: String, quien: String = "") {
        if paso == "inicio" {
            let manana = Calendar.current.startOfDay(for: Date().addingTimeInterval(86400.0)).addingTimeInterval(21.0 * 3600.0)
            var p = Partido(id: "venis", formato: .cinco, direccion: "Canchas Pacífico", zona: "Palermo", lugar: Coordenada(latitud: -34.5780, longitud: -58.4260), fecha: manana, organizadorId: "bruno", organizadorNombre: "Bruno D.", cupos: [Cupo(posicion: .arquero, cantidad: 1), Cupo(posicion: .ala, cantidad: 6), Cupo(posicion: .pivot, cantidad: 2)], precio: 0, pagoJugador: 0)
            p.puestoOrganizador = "arquero"
            p.aceptados = [perfil.id: "ala", "sofi": "ala", "nico": "ala", "lucia": "ala", "t2": "ala", "t3": "ala", "t1": "arquero", "t4": "pivot", "martin": "pivot"]
            datos.partidos.removeAll { $0.id == "venis" }
            datos.partidos.insert(p, at: 0)
            return
        }
        guard let i = datos.partidos.firstIndex(where: { $0.id == "venis" }) else { return }
        datos.partidos[i].confirmados[quien == "yo" ? perfil.id : quien] = true
    }

    func demoIndeciso(paso: String, quien: String = "", opcion: Int = 0, texto: String = "") {
        switch paso {
        case "inicio":
            if let i = grupos.firstIndex(where: { $0.id == "g-pibes" }) { grupos[i].codigo = "K7QW2M9XPA" }
            // Jueves 21, viernes 20 y sábado 18 de la semana que viene, como dice la voz del reel.
            let cal = Calendar.current
            let hoy = cal.startOfDay(for: Date())
            let hastaJueves = (5 - cal.component(.weekday, from: hoy) + 7) % 7
            let jueves = hoy.addingTimeInterval(Double(hastaJueves == 0 ? 7 : hastaJueves) * 86400.0)
            let horarios: [Date] = [jueves.addingTimeInterval(21.0 * 3600.0), jueves.addingTimeInterval(86400.0 + 20.0 * 3600.0), jueves.addingTimeInterval(2.0 * 86400.0 + 18.0 * 3600.0)]
            encuestasPorGrupo["g-pibes"]?[0].horarios = horarios
            encuestasPorGrupo["g-pibes"]?[0].opciones = horarios.map { Encuesta.textoHorario($0) }
            encuestasPorGrupo["g-pibes"]?[0].votos = [:]
            let antes: [(String, String, String, Double)] = [("nico", "Nico R.", "¿Jugamos esta semana? ⚽", 4.0), ("bruno", "Bruno D.", "Yo el jueves no puedo", 3.0), ("lucia", "Lucía M.", "¿Y el viernes?", 2.0), ("nico", "Nico R.", "¿Al final qué onda? 🤔", 1.0), ("yo", "Juan", "Listo, armé la votación arriba 👆 voten ahí", 0.01)]
            mensajesPorGrupo["g-pibes"] = antes.enumerated().map { i, m in
                Mensaje(id: "mi\(i)", partidoId: "g-pibes", autorId: m.0, autorNombre: m.1, texto: m.2, fecha: Date().addingTimeInterval(-m.3 * 86400.0))
            }
        case "voto":
            encuestasPorGrupo["g-pibes"]?[0].votos[quien] = opcion
        case "mensaje":
            let nombres: [String: String] = ["bruno": "Bruno D.", "nico": "Nico R.", "sofi": "Sofi A.", "lucia": "Lucía M.", "yo": "Juan"]
            let nuevo = Mensaje(id: "mv\(quien)", partidoId: "g-pibes", autorId: quien, autorNombre: nombres[quien] ?? quien, texto: texto, fecha: Date())
            mensajesPorGrupo["g-pibes"] = (mensajesPorGrupo["g-pibes"] ?? []) + [nuevo]
        default:
            encuestasPorGrupo["g-pibes"]?[0].cerrada = true
        }
    }

    func cargarNovedadesDemo() {
        cargarRevanchaDemo()
        let ahora = Date()
        feed = [
            Actividad(id: "a1", autorId: "nico", autorNombre: "Nico R.", tipo: "partido", texto: "armó un partido el jue 21:00 en Canchas Pacífico (faltan 2)", partidoId: "p8", fecha: ahora.addingTimeInterval(-900), reacciones: ["sofi": "🔥", "bruno": "⚽"]),
            Actividad(id: "a2", autorId: "lucia", autorNombre: "Lucía M.", tipo: "logro", texto: "consiguió el logro Goleadora", fecha: ahora.addingTimeInterval(-3 * 3600), reacciones: ["nico": "👏", "sofi": "👏", "bruno": "🔥"]),
            Actividad(id: "a3", autorId: "bruno", autorNombre: "Bruno D.", tipo: "sumo", texto: "se sumó a un partido el sáb 18:00 en Complejo Belgrano", fecha: ahora.addingTimeInterval(-7 * 3600)),
            Actividad(id: "a4", autorId: "sofi", autorNombre: "Sofi A.", tipo: "logro", texto: "completó la racha de 4 semanas seguidas", fecha: ahora.addingTimeInterval(-26 * 3600), reacciones: ["lucia": "💪"]),
        ]
        func dia(_ d: Double, _ h: Int) -> Date {
            let base = Calendar.current.startOfDay(for: ahora.addingTimeInterval(d * 86400.0))
            return base.addingTimeInterval(Double(h) * 3600.0)
        }
        let horarios: [Date] = [dia(2, 21), dia(3, 20), dia(4, 18)]
        var votacion = Encuesta(id: "e-demo", grupoId: "g-pibes", autorId: "yo", autorNombre: "Juan", pregunta: "¿Cuándo jugamos la revancha?", opciones: horarios.map { Encuesta.textoHorario($0) }, fecha: ahora.addingTimeInterval(-1800))
        votacion.horarios = horarios
        votacion.votos = ["bruno": 0, "sofi": 0, "nico": 1, "lucia": 0]
        encuestasPorGrupo["g-pibes"] = [votacion]
        var fotos: [FotoPartido] = []
        for (i, url) in imagenesDemo().enumerated() {
            var f = FotoPartido(id: "demo\(i)", autorId: ["yo", "nico", "sofi", "lucia"][i % 4], autorNombre: ["Juan", "Nico R.", "Sofi A.", "Lucía M."][i % 4], fecha: ahora.addingTimeInterval(Double(-3600 * (4 - i))))
            f.local = url
            fotos.append(f)
        }
        fotosPorPartido["rv1"] = fotos
        func jugador(_ id: String, _ nombre: String, _ km: Int, _ puesto: Posicion) -> JugadorCerca {
            JugadorCerca(perfil: Perfil(id: id, nombre: nombre, puestos: ["5": puesto.rawValue], zona: "Palermo", punto: Coordenada(latitud: -34.58, longitud: -58.43), radioKm: 5, appMapas: .sistema), km: km, puesto: puesto)
        }
        demoCerca = [jugador("tomi", "Tomi G.", 1, .arquero), jugador("fede", "Fede L.", 2, .ala), jugador("caro", "Caro P.", 3, .cierre), jugador("mati", "Mati S.", 4, .ala)]
    }

    func cargarTorneosDemo() {
        let nombres = ["yo": "Los Pibes", "b": "Atlético Martes", "c": "Villa Pelota", "d": "Deportivo Asado"]
        let ids = ["yo", "b", "c", "d"]
        func liga() -> [PartidoTorneo] {
            var lista = Fixture.armar(ids)
            let orden = ["yo": 0, "b": 1, "c": 2, "d": 3]
            for i in lista.indices {
                let gana = (orden[lista[i].local] ?? 0) < (orden[lista[i].visitante] ?? 0)
                lista[i].golesLocal = gana ? 3 : 1
                lista[i].golesVisitante = gana ? 1 : 3
            }
            return lista
        }
        let lugar = Coordenada(latitud: -34.5822, longitud: -58.4312)
        let inicio = Date().addingTimeInterval(-28 * 86400)
        var semis = Torneo(id: "demo-semis", nombre: "Copa de los Jueves", formato: .cinco, zona: "Palermo", lugar: lugar, fecha: inicio, organizadorId: "martin", organizadorNombre: "Martín V.", maxEquipos: 4, estado: .jugando)
        semis.partidos = liga()
        var semisJugadas = Fixture.faseFinal(Fixture.tabla(ids.map { Equipo(id: $0, torneoId: "demo-semis", nombre: nombres[$0] ?? "") }, semis.partidos))
        semisJugadas[0].golesLocal = 2
        semisJugadas[0].golesVisitante = 0
        semis.partidos += semisJugadas
        var final = semis
        final.id = "demo-final"
        final.nombre = "Liga de Verano"
        final.estado = .terminado
        final.partidos[final.partidos.count - 1].golesLocal = 2
        final.partidos[final.partidos.count - 1].golesVisitante = 2
        final.partidos[final.partidos.count - 1].golesLocal = 5
        final.partidos[final.partidos.count - 1].golesVisitante = 4
        if var ultima = Fixture.finalPendiente(final.partidos) {
            ultima.golesLocal = 3
            ultima.golesVisitante = 1
            final.partidos.append(ultima)
        }
        // Uno con inscripción abierta: dos equipos, a uno le faltan jugadores, y yo anotado sin equipo.
        let abierto = Torneo(id: "demo-abierto", nombre: "Copa Palermo", formato: .cinco, zona: "Palermo", lugar: lugar, fecha: Date().addingTimeInterval(5 * 86400), organizadorId: "martin", organizadorNombre: "Martín V.", maxEquipos: 6)
        torneos = [abierto, semis, final]
        for t in [semis, final] {
            equiposPorTorneo[t.id] = ids.map { Equipo(id: $0, torneoId: t.id, nombre: nombres[$0] ?? "") }
            inscriptosPorTorneo[t.id] = [Inscripto(id: perfil.id, torneoId: t.id, nombre: perfil.nombre, equipo: "yo")]
        }
        equiposPorTorneo[abierto.id] = [Equipo(id: "lp", torneoId: abierto.id, nombre: "Los Pibes"), Equipo(id: "am", torneoId: abierto.id, nombre: "Atlético Martes")]
        let gente: [(String, String, String)] = [("lp", "Fede", "lp"), ("lp1", "Santi", "lp"), ("lp2", "Gonza", "lp"), ("lp3", "Mati", "lp"), ("lp4", "Leo", "lp"), ("lp5", "Rodri", "lp"),
                                                 ("am", "Caro", "am"), ("am1", "Pablo", "am"), ("am2", "Ezequiel", "am"),
                                                 ("s1", "Nico", ""), ("s2", "Lucía", "")]
        inscriptosPorTorneo[abierto.id] = gente.map { Inscripto(id: $0.0, torneoId: abierto.id, nombre: $0.1, equipo: $0.2) }
            + [Inscripto(id: perfil.id, torneoId: abierto.id, nombre: perfil.nombre, equipo: "")]
    }

    /// Para grabar el reel "Falta 1": mi partido de hoy en 2 horas, con un solo lugar libre (arquero).
    func cargarFalta1Demo() {
        let hora = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 / 3600.0).rounded(.down) * 3600.0 + 2 * 3600.0)
        let partido = Partido(id: "f1", formato: .cinco, direccion: "La Canchita", zona: "Palermo", lugar: Coordenada(latitud: -34.5880, longitud: -58.4260), fecha: hora, organizadorId: perfil.id, organizadorNombre: perfil.nombre,
                              cupos: [Cupo(posicion: .arquero, cantidad: 1)], aceptados: ["martin": "pivot", "sofi": "cierre", "nico": "ala", "bruno": "ala"], precio: 4500)
        datos.partidos.removeAll { $0.id == "f1" }
        datos.partidos.insert(partido, at: 0)
    }

    /// Para grabar: un arquero pide entrar como refuerzo.
    func demoPedidoFalta1(_ partidoId: String) {
        datos.solicitudes.append(Solicitud(id: "f1_tomi", partidoId: partidoId, organizadorId: perfil.id, jugadorId: "tomi", jugadorNombre: "Tomi G.", posicion: .arquero, estado: .pendiente, alquilado: true))
    }

    /// Para grabar: el capitán de Atlético Martes me invita.
    func demoInvitar() {
        invitacionesRecibidas["demo-abierto"] = [Invitacion(torneoId: "demo-abierto", equipo: "am", jugador: perfil.id, nombreEquipo: "Atlético Martes")]
    }
    #endif

    func esOrganizador(_ torneo: Torneo) -> Bool { torneo.organizadorId == perfil.id }

    func equipos(_ torneoId: String) -> [Equipo] {
        (equiposPorTorneo[torneoId] ?? []).sorted { $0.nombre < $1.nombre }
    }

    func inscriptos(_ torneoId: String) -> [Inscripto] {
        (inscriptosPorTorneo[torneoId] ?? []).sorted { $0.nombre < $1.nombre }
    }

    func jugadores(_ equipo: Equipo) -> [Inscripto] {
        inscriptos(equipo.torneoId).filter { $0.equipo == equipo.id }
    }

    /// Anotados sin equipo, o cuyo equipo ya no existe.
    func sueltos(_ torneoId: String) -> [Inscripto] {
        let ids = Set(equipos(torneoId).map { $0.id })
        return inscriptos(torneoId).filter { !ids.contains($0.equipo) }
    }

    func miInscripcion(_ torneoId: String) -> Inscripto? {
        inscriptos(torneoId).first(where: { $0.id == perfil.id })
    }

    /// Titulares más 3 suplentes.
    func cupoEquipo(_ torneo: Torneo) -> Int { torneo.formato.rawValue + 3 }

    func nombreEquipo(_ torneoId: String, _ equipoId: String) -> String {
        equipos(torneoId).first(where: { $0.id == equipoId })?.nombre ?? "Equipo eliminado"
    }

    func tabla(_ torneo: Torneo) -> [FilaTabla] { Fixture.tabla(equipos(torneo.id), torneo.partidos) }

    // Empieza y deja de escuchar los equipos e inscriptos de un torneo.
    func abrirTorneo(_ id: String) { nube?.seguirTorneo(id) }
    func cerrarTorneo(_ id: String) { nube?.dejarTorneo(id) }

    @discardableResult func crearTorneo(nombre: String, formato: Formato, tipo: TipoPartido = .abierto, maxEquipos: Int, zona: String, lugar: Coordenada, fecha: Date) -> Bool {
        guard puedeCambiar() else { return false }
        let limpio = String(nombre.trimmingCharacters(in: .whitespaces).prefix(40))
        guard !limpio.isEmpty else { return false }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return false
        }
        var torneo = Torneo(id: UUID().uuidString, nombre: limpio, formato: formato, zona: String(zona.prefix(60)), lugar: lugar, fecha: fecha, organizadorId: perfil.id, organizadorNombre: perfil.nombre, maxEquipos: min(8, max(3, maxEquipos)))
        torneo.tipo = tipo
        torneos.append(torneo)
        guardar(.torneo(torneo))
        return true
    }

    /// Anota un equipo nuevo con su capitán. El equipo usa el id del capitán.
    func anotarEquipo(_ torneoId: String, nombre: String) {
        guard puedeCambiar(), let torneo = torneo(torneoId), torneo.estado == .inscripcion, miInscripcion(torneoId) == nil else { return }
        guard equipos(torneoId).count < torneo.maxEquipos else {
            aviso = "Ya se anotaron todos los equipos. Podés anotarte suelto."
            return
        }
        let limpio = String(nombre.trimmingCharacters(in: .whitespaces).prefix(30))
        guard !limpio.isEmpty else { return }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        let equipo = Equipo(id: perfil.id, torneoId: torneoId, nombre: limpio)
        let yo = Inscripto(id: perfil.id, torneoId: torneoId, nombre: perfil.nombre, equipo: perfil.id)
        equiposPorTorneo[torneoId] = (equiposPorTorneo[torneoId] ?? []) + [equipo]
        inscriptosPorTorneo[torneoId] = (inscriptosPorTorneo[torneoId] ?? []).filter { $0.id != yo.id } + [yo]
        guardar(.equipo(equipo, yo))
    }

    /// Me anoto en un equipo, o suelto si equipoId está vacío.
    func sumarme(_ torneoId: String, a equipoId: String) {
        guard puedeCambiar(), let torneo = torneo(torneoId), torneo.estado == .inscripcion else { return }
        // El capitán no puede irse de su propio equipo: tiene que darlo de baja.
        guard equiposPorTorneo[torneoId]?.contains(where: { $0.id == perfil.id }) != true else { return }
        if let equipo = equipos(torneoId).first(where: { $0.id == equipoId }), jugadores(equipo).count >= cupoEquipo(torneo) {
            aviso = "Ese equipo ya está completo."
            return
        }
        let yo = Inscripto(id: perfil.id, torneoId: torneoId, nombre: perfil.nombre, equipo: equipoId)
        inscriptosPorTorneo[torneoId] = (inscriptosPorTorneo[torneoId] ?? []).filter { $0.id != yo.id } + [yo]
        guardar(.inscripto(yo))
    }

    /// Me borro del torneo. Si era capitán, también se borra mi equipo y sus jugadores quedan sueltos.
    func salirDelTorneo(_ torneoId: String) {
        guard puedeCambiar(), let torneo = torneo(torneoId), torneo.estado == .inscripcion, let yo = miInscripcion(torneoId) else { return }
        if let equipo = equiposPorTorneo[torneoId]?.first(where: { $0.id == perfil.id }) {
            equiposPorTorneo[torneoId] = (equiposPorTorneo[torneoId] ?? []).filter { $0.id != equipo.id }
            guardar(.bajaEquipo(equipo))
        }
        inscriptosPorTorneo[torneoId] = (inscriptosPorTorneo[torneoId] ?? []).filter { $0.id != yo.id }
        guardar(.bajaInscripto(yo))
    }

    /// El organizador pone a un jugador suelto en un equipo.
    func ubicar(_ inscripto: Inscripto, en equipoId: String) {
        guard puedeCambiar(), let torneo = torneo(inscripto.torneoId), esOrganizador(torneo), torneo.estado == .inscripcion else { return }
        var cambiado = inscripto
        cambiado.equipo = equipoId
        inscriptosPorTorneo[inscripto.torneoId] = (inscriptosPorTorneo[inscripto.torneoId] ?? []).filter { $0.id != inscripto.id } + [cambiado]
        guardar(.inscripto(cambiado))
    }

    /// Cierra la inscripción y arma el fixture. Hacen falta al menos 3 equipos.
    func empezarTorneo(_ torneoId: String) {
        guard puedeCambiar(), var torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado == .inscripcion else { return }
        let ids = equipos(torneoId).map { $0.id }
        guard ids.count >= 3 else {
            aviso = "Hacen falta al menos 3 equipos para empezar."
            return
        }
        torneo.partidos = Fixture.armar(ids)
        torneo.estado = .jugando
        cambiarTorneo(torneo)
    }

    func cargarResultado(_ torneoId: String, partidoId: String, local: Int, visitante: Int) {
        guard puedeCambiar(), var torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado == .jugando,
              let indice = torneo.partidos.firstIndex(where: { $0.id == partidoId }) else { return }
        torneo.partidos[indice].golesLocal = min(99, max(0, local))
        torneo.partidos[indice].golesVisitante = min(99, max(0, visitante))
        // Con las dos semis jugadas, se arma la final.
        if let final = Fixture.finalPendiente(torneo.partidos) { torneo.partidos.append(final) }
        cambiarTorneo(torneo)
    }

    /// Equipo que capitaneo en este partido, si juego en él como capitán.
    func miEquipoComoCapitan(_ partido: PartidoTorneo, torneoId: String) -> String? {
        guard equiposPorTorneo[torneoId]?.contains(where: { $0.id == perfil.id }) == true,
              partido.local == perfil.id || partido.visitante == perfil.id else { return nil }
        return perfil.id
    }

    func resultados(_ torneoId: String, _ partidoId: String) -> [ResultadoCapitan] {
        (resultadosPorTorneo[torneoId] ?? []).filter { $0.partidoId == partidoId }
    }

    /// El capitán carga cómo salió su partido. Si el otro capitán carga lo mismo, queda.
    func proponerResultado(_ torneoId: String, partido: PartidoTorneo, local: Int, visitante: Int) {
        guard puedeCambiar(), let torneo = torneo(torneoId), torneo.estado == .jugando,
              let equipo = miEquipoComoCapitan(partido, torneoId: torneoId) else { return }
        let r = ResultadoCapitan(torneoId: torneoId, partidoId: partido.id, equipo: equipo, golesLocal: min(99, max(0, local)), golesVisitante: min(99, max(0, visitante)))
        resultadosPorTorneo[torneoId] = (resultadosPorTorneo[torneoId] ?? []).filter { $0.id != r.id } + [r]
        guardar(.resultadoCapitan(r))
        aplicarResultadosCoincidentes(torneoId)
    }

    /// Quien organiza pasa a la tabla los partidos donde los dos capitanes cargaron lo mismo.
    private func aplicarResultadosCoincidentes(_ torneoId: String) {
        guard let torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado == .jugando else { return }
        let lista = resultadosPorTorneo[torneoId] ?? []
        for partido in torneo.partidos where !partido.jugado {
            if let (gl, gv) = Fixture.coinciden(partido, lista), !(partido.esFaseFinal && gl == gv) {
                cargarResultado(torneoId, partidoId: partido.id, local: gl, visitante: gv)
            }
        }
    }

    /// Cuando terminó la liga, arma semis (o la final) con la tabla.
    func armarFaseFinal(_ torneoId: String) {
        guard puedeCambiar(), var torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado == .jugando,
              !torneo.partidos.contains(where: { $0.esFaseFinal }),
              torneo.partidos.filter({ !$0.jugado }).isEmpty else { return }
        torneo.partidos += Fixture.faseFinal(tabla(torneo))
        cambiarTorneo(torneo)
    }

    func terminarTorneo(_ torneoId: String) {
        guard puedeCambiar(), var torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado == .jugando else { return }
        torneo.estado = .terminado
        cambiarTorneo(torneo)
    }

    func cancelarTorneo(_ torneoId: String) {
        guard puedeCambiar(), var torneo = torneo(torneoId), esOrganizador(torneo), torneo.estado != .terminado else { return }
        torneo.estado = .cancelado
        cambiarTorneo(torneo)
    }

    // MARK: Organizar un partido

    /// Quiénes juegan, con su nombre si ya llegó su perfil.
    func jugadoresDe(_ partido: Partido) -> [Persona] {
        let aceptados = partido.aceptados.keys.sorted().map { id in
            let nombre = id == perfil.id ? "Vos" : (jugador(id)?.nombre ?? datos.solicitudes.first(where: { $0.jugadorId == id })?.jugadorNombre ?? "Jugador")
            return Persona(id: id, nombre: nombre)
        }
        // Quien organiza va primero, si juega.
        guard !partido.puestoOrganizador.isEmpty else { return aceptados }
        let organizador = Persona(id: partido.organizadorId, nombre: partido.organizadorId == perfil.id ? "Vos (organizás)" : partido.organizadorNombre + " (organiza)")
        return [organizador] + aceptados
    }

    /// De qué juega cada uno en el partido, quien organiza incluido.
    func puestoEn(_ partido: Partido, _ id: String) -> Posicion? {
        if id == partido.organizadorId && !partido.puestoOrganizador.isEmpty { return Posicion(rawValue: partido.puestoOrganizador) }
        return Posicion(rawValue: partido.aceptados[id] ?? "")
    }

    /// Pide los perfiles de los aceptados que todavía no se trajeron.
    func traerJugadoresDe(_ partido: Partido) {
        // Los que juegan y los que tienen el lugar guardado (menos los que no tienen la app).
        let ids: [String] = Array(partido.aceptados.keys) + partido.reservados.keys.filter { !$0.hasPrefix("ext:") }
        for id in ids where id != perfil.id && !jugadoresPedidos.contains(id) {
            jugadoresPedidos.insert(id)
            nube?.traerJugador(id)
        }
    }

    /// Saco a un aceptado. Solo con más de 3 horas de anticipación.
    func sacar(_ partidoId: String, jugadorId: String) {
        guard puedeCambiar(), let partido = partido(partidoId), esMio(partido), partido.aceptados[jugadorId] != nil else { return }
        guard partido.horasParaEmpezar() > Partido.horasSacar else {
            aviso = "Falta menos de \(Int(Partido.horasSacar)) horas: ya no podés sacar a nadie. Si no viene, marcalo después del partido."
            return
        }
        guard let indice = datos.solicitudes.firstIndex(where: { $0.partidoId == partidoId && $0.jugadorId == jugadorId && $0.estado == .aceptada }) else { return }
        datos.solicitudes[indice].estado = .rechazada
        if let lugar = datos.partidos.firstIndex(where: { $0.id == partidoId }) {
            datos.partidos[lugar].aceptados[jugadorId] = nil
        }
        guardar(.sacar(datos.solicitudes[indice]))
    }

    /// Cambia fecha, cancha, cupos, precio o nota. No deja bajar un puesto por debajo de los ya aceptados.
    @discardableResult func editar(_ partidoId: String, fecha: Date, direccion: String, cupos: [Cupo], precio: Int, nota: String, nivel: Nivel, tipo: TipoPartido, alias: String, gratis: Bool = false, esperaAutomatica: Bool, fijo: Bool, cadaDias: Int = 7, vecesFijo: Int = 0) -> Bool {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return false }
        let limpia = String(direccion.trimmingCharacters(in: .whitespacesAndNewlines).prefix(100))
        let notaLimpia = String(nota.trimmingCharacters(in: .whitespacesAndNewlines).prefix(140))
        guard !limpia.isEmpty, fecha > Date() else { return false }
        if Moderacion.ofensivo(limpia + " " + notaLimpia) {
            aviso = Moderacion.aviso
            return false
        }
        let actual = datos.partidos[indice]
        let nuevos = cupos.filter { $0.cantidad > 0 }
        for posicion in Set(actual.aceptados.values) {
            let ocupados = actual.aceptados.values.filter { $0 == posicion }.count
            let lugares = nuevos.filter { $0.posicion.rawValue == posicion }.reduce(0) { $0 + $1.cantidad }
            if lugares < ocupados {
                aviso = "Ya hay \(ocupados) aceptados de \(Posicion(rawValue: posicion)?.nombre.lowercased() ?? posicion): no podés dejar menos lugares."
                return false
            }
        }
        guard !nuevos.isEmpty else { return false }
        datos.partidos[indice].fecha = fecha
        datos.partidos[indice].direccion = limpia
        datos.partidos[indice].cupos = nuevos
        datos.partidos[indice].precio = gratis ? 0 : max(0, min(1_000_000, precio))
        datos.partidos[indice].gratis = gratis
        datos.partidos[indice].nota = notaLimpia
        datos.partidos[indice].nivel = nivel
        datos.partidos[indice].tipo = tipo
        datos.partidos[indice].alias = gratis ? "" : String(alias.replacingOccurrences(of: " ", with: "").prefix(60))
        datos.partidos[indice].esperaAutomatica = esperaAutomatica
        // Un vs no puede ser fijo: son dos partidos enlazados.
        datos.partidos[indice].fijo = fijo && !datos.partidos[indice].esVs
        datos.partidos[indice].cadaDias = Partido.intervalos.contains(cadaDias) ? cadaDias : 7
        datos.partidos[indice].vecesFijo = max(0, min(52, vecesFijo))
        guardar(.edicion(datos.partidos[indice]))
        // En un vs, el rival juega en la misma cancha y a la misma hora.
        let rivalId = datos.partidos[indice].vsId
        if let otro = datos.partidos.firstIndex(where: { $0.id == rivalId }), esMio(datos.partidos[otro]) {
            datos.partidos[otro].fecha = fecha
            datos.partidos[otro].direccion = limpia
            datos.partidos[otro].precio = max(0, min(1_000_000, precio))
            datos.partidos[otro].nota = notaLimpia
            datos.partidos[otro].nivel = nivel
            datos.partidos[otro].tipo = tipo
            guardar(.edicion(datos.partidos[otro]))
        }
        return true
    }

    /// Texto para compartir un partido por WhatsApp.
    func textoParaCompartir(_ partido: Partido) -> String {
        var texto = "\(titulo(partido)) para \(partido.formato.nombre)"
        texto += " · \(partido.nivel.nombre)\(partido.tipo == .abierto ? "" : " · \(partido.tipo.nombre)")"
        texto += "\n\(partido.direccion)\(partido.zona.isEmpty ? "" : ", \(partido.zona)")"
        texto += "\n\(Fechas.dia(partido.fecha)) a las \(Fechas.hora(partido.fecha))"
        if partido.precio > 0 { texto += " · $\(partido.precio) por jugador" }
        // El enlace abre One en este partido; si no la tienen, lleva a bajarla.
        texto += "\n\nSumate desde One: \(Tienda.paginaPartido)\(partido.id)"
        return texto
    }

    // MARK: Partido fijo, repetir y lugares guardados

    /// La misma hora una semana después o, si eso ya pasó, la primera semana que todavía no llegó.
    func proximaSemana(_ partido: Partido, desde ahora: Date = Date()) -> Date {
        var fecha = partido.fecha.addingTimeInterval(7.0 * 86400.0)
        while fecha < ahora.addingTimeInterval(3600.0) { fecha = fecha.addingTimeInterval(7.0 * 86400.0) }
        return fecha
    }

    /// Los lugares guardados para repetir un partido: los que ya los tenían y los que jugaron (menos quien organiza).
    static func guardadosParaRepetir(_ partido: Partido) -> [String: String] {
        var guardados: [String: String] = partido.reservados
        for (id, puesto) in partido.aceptados {
            if id != partido.organizadorId { guardados[id] = puesto }
        }
        // Las reglas aceptan hasta 22.
        if guardados.count > 22 {
            var recortados: [String: String] = [:]
            for id in guardados.keys.sorted().prefix(22) { recortados[id] = guardados[id] }
            return recortados
        }
        return guardados
    }

    /// Arma el mismo partido otra semana, con lugar guardado para los que jugaron. Devuelve el id del nuevo.
    @discardableResult func repetir(_ partidoId: String) -> String? {
        // En un vs es la revancha: se arma mi lado con el mismo nombre de equipo, y después se desafía al rival.
        guard puedeCambiar(), let viejo = partido(partidoId), esMio(viejo) else { return nil }
        let nuevo = Partido(
            id: UUID().uuidString, formato: viejo.formato, direccion: viejo.direccion, zona: viejo.zona, lugar: viejo.lugar,
            fecha: proximaSemana(viejo), organizadorId: perfil.id, organizadorNombre: perfil.nombre,
            cupos: viejo.cupos, aceptados: [:], cancelado: false, precio: viejo.precio, nota: viejo.nota,
            puestoOrganizador: viejo.puestoOrganizador, privado: viejo.privado, grupoId: viejo.grupoId,
            reservados: Tienda.guardadosParaRepetir(viejo), invitados: [:],
            nivel: viejo.nivel, tipo: viejo.tipo, alias: viejo.alias, gratis: viejo.gratis, esperaAutomatica: viejo.esperaAutomatica
        )
        var armado = nuevo
        armado.equipo = viejo.equipo
        datos.partidos.append(armado)
        guardar(.partido(armado))
        if viejo.esVs, let rival = partido(viejo.vsId) {
            // Aviso en el chat del partido viejo: lo ven los que jugaron de mi lado.
            enviar("🔁 \(viejo.equipo.isEmpty ? perfil.nombre : viejo.equipo) quiere la revancha contra \(rival.equipo.isEmpty ? rival.organizadorNombre : rival.equipo): \(Fechas.dia(armado.fecha)) a las \(Fechas.hora(armado.fecha)).", a: viejo.id)
        }
        Metricas.evento("partido_repetido", ["formato": "\(viejo.formato.rawValue)"])
        return nuevo.id
    }

    /// Quien organiza libera un lugar guardado que nadie confirmó (por ejemplo, uno del partido fijo que esta semana no viene).
    func liberarGuardado(_ partidoId: String, _ id: String) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]),
              let puesto = datos.partidos[indice].reservados[id], datos.partidos[indice].aceptados[id] == nil else { return }
        var guardados = datos.partidos[indice].reservados
        guardados.removeValue(forKey: id)
        datos.partidos[indice].reservados = guardados
        guardar(.guardados(partidoId, guardados, puesto))
    }

    /// Los que se anotaron por el link en un partido mío, del primero al último.
    func anotadosWeb(de partidoId: String) -> [AnotadoWeb] {
        anotadosWeb.filter { $0.partidoId == partidoId }.sorted { $0.fecha < $1.fecha }
    }

    /// Acepta (queda con su lugar guardado, como un amigo sin la app) o no a alguien que se anotó por el link.
    func responderAnotado(_ anotado: AnotadoWeb, aceptar: Bool) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == anotado.partidoId }), esMio(datos.partidos[indice]) else { return }
        guard aceptar else {
            anotadosWeb = anotadosWeb.filter { $0.id != anotado.id }
            guardar(.anotadoWeb(anotado, nil))
            return
        }
        let partido = datos.partidos[indice]
        let clave = "ext:\(anotado.nombre)"
        if partido.reservados[clave] == nil {
            // Si se llenó mientras tanto, queda el pedido: puede sumar un lugar y aceptarlo después.
            guard libres(partido, anotado.posicion) > 0 else {
                aviso = "Ya no queda lugar de \(anotado.posicion.nombre.lowercased()). Sumá uno en Editar partido y aceptalo."
                return
            }
            guard partido.reservados.count < 22 else {
                aviso = "Ya hay muchos lugares guardados en este partido."
                return
            }
        }
        var guardados = partido.reservados
        guardados[clave] = anotado.posicion.rawValue
        datos.partidos[indice].reservados = guardados
        anotadosWeb = anotadosWeb.filter { $0.id != anotado.id }
        guardar(.anotadoWeb(anotado, guardados))
    }

    // MARK: Falta uno cerca

    /// Quien organiza puede pedir ayuda a los de la zona: falta gente, empieza en menos de 3 días y es abierto a todos.
    func puedeAvisarUrgente(_ partido: Partido, ahora: Date = Date()) -> Bool {
        let horas = partido.horasParaEmpezar(ahora)
        return !esVisitante && esMio(partido) && !partido.cancelado && !partido.privado && partido.grupoId.isEmpty
            && horas > 0 && horas < 72 && lugaresLibres(partido) > 0
    }

    /// Ya pidió ayuda: lo anota el servidor en el partido y, mientras tanto, lo recuerda la app.
    func yaAvisoUrgente(_ partido: Partido) -> Bool {
        partido.urgente > 0 || urgentesPedidos.contains(partido.id)
    }

    /// Les avisa a los jugadores de la zona que falta gente. Una sola vez por partido.
    /// Alquilar jugador: solo en las últimas 24 horas, en un partido mío al que le falta gente.
    func puedeAlquilar(_ partido: Partido, ahora: Date = Date()) -> Bool {
        let horas = partido.horasParaEmpezar(ahora)
        return !esVisitante && esMio(partido) && !partido.cancelado && horas > 0 && horas < 24 && lugaresLibres(partido) > 0
    }

    /// Los alquilados que ya acepté en un partido: a cada uno le debo lo ofrecido.
    func alquiladosAceptados(_ partido: Partido) -> [Solicitud] {
        datos.solicitudes.filter { $0.partidoId == partido.id && $0.alquilado && $0.estado == .aceptada }
    }

    /// Alquilar jugador: quien organiza ofrece pagarle a cada jugador que venga (0 lo saca).
    func ofrecerPago(_ partidoId: String, monto: Int) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        datos.partidos[indice].pagoJugador = max(0, min(1_000_000, monto))
        guardar(.edicion(datos.partidos[indice]))
        if monto > 0 { Metricas.evento("pago_jugador", ["monto": "\(monto)"]) }
    }

    func avisarUrgente(_ partidoId: String) {
        guard puedeCambiar(), let partido = partido(partidoId), puedeAvisarUrgente(partido), !yaAvisoUrgente(partido) else { return }
        urgentesPedidos.insert(partidoId)
        guardar(.urgente(partidoId, partido.pagoJugador))
        Metricas.evento("aviso_urgente", ["formato": "\(partido.formato.rawValue)"])
    }

    /// Anota o saca este teléfono de los avisos de su zona, según lo que eligió en Configurar.
    /// Se llama al entrar, al cambiar de zona y al prenderlo o apagarlo.
    func actualizarCerca() {
        guard let nube, !esVisitante else { return }
        let antes = Cerca.anotados
        let nuevos = Cerca.activado ? Cerca.temas(perfil.punto, puestos: Cerca.puestos) : [String]()
        Cerca.anotados = nuevos
        Task { @MainActor in await nube.anotarCerca(nuevos, antes: antes) }
        sincronizarDisponible()
    }

    // MARK: Fotos del partido

    private(set) var fotosPorPartido: [String: [FotoPartido]] = [:]

    /// Jugué este partido (o lo organicé): puedo ver y subir fotos.
    func jugue(_ partido: Partido) -> Bool { esMio(partido) || partido.aceptados[perfil.id] != nil }

    func fotos(_ partidoId: String) -> [FotoPartido] {
        (fotosPorPartido[partidoId] ?? []).filter { $0.visible(para: perfil.id) }
    }

    func cargarFotos(_ partido: Partido) async {
        guard let nube, !esVisitante, jugue(partido) else { return }
        fotosPorPartido[partido.id] = await nube.traerFotos(partido.id)
    }

    /// nil si quedó; si no, el motivo (por ejemplo, la IA la rechazó o se llegó al límite).
    func subirFoto(_ datos: Data, a partido: Partido) async -> String? {
        guard puedeCambiar(), let nube else { return "Necesitás internet para subir fotos." }
        let mias = (fotosPorPartido[partido.id] ?? []).filter { $0.autorId == perfil.id }.count
        if mias >= FotoPartido.maximoPorPersona { return "Podés subir hasta \(FotoPartido.maximoPorPersona) fotos por partido." }
        let problema = await nube.fotoPartido(partido.id, datos: datos)
        if problema == nil {
            await cargarFotos(partido)
            // A los que jugaron les llega "subieron fotos" (el servidor manda uno por día por partido).
            if let mia = (fotosPorPartido[partido.id] ?? []).filter({ $0.autorId == perfil.id }).max(by: { $0.fecha < $1.fecha }) {
                await nube.avisarSuelto(["tipo": "fotosPartido", "partidoId": partido.id, "fotoId": mia.id])
            }
        }
        return problema
    }

    func borrarFoto(_ foto: FotoPartido, de partido: Partido) async {
        guard puedeCambiar(), let nube else { return }
        fotosPorPartido[partido.id] = (fotosPorPartido[partido.id] ?? []).filter { $0.id != foto.id }
        if let problema = await nube.fotoPartido(partido.id, datos: nil, borrar: foto.id) { aviso = problema }
    }

    func reportarFoto(_ foto: FotoPartido, de partido: Partido) {
        guard puedeCambiar(), let nube else { return }
        if var lista = fotosPorPartido[partido.id], let i = lista.firstIndex(where: { $0.id == foto.id }) {
            lista[i].reportes.append(perfil.id)
            fotosPorPartido[partido.id] = lista
        }
        aviso = "Gracias. La foto ya no se te muestra y la vamos a revisar."
        Task { @MainActor in await nube.reportarFoto(partido.id, fotoId: foto.id) }
    }

    // MARK: Feed de amigos

    /// Mis amigos ven lo que hago (por defecto, sí).
    var mostrarMiActividad: Bool {
        UserDefaults.standard.object(forKey: "one_mostrar_actividad") == nil ? true : UserDefaults.standard.bool(forKey: "one_mostrar_actividad")
    }
    /// Veo el feed de mis amigos (por defecto, sí).
    var verFeed: Bool {
        UserDefaults.standard.object(forKey: "one_ver_feed") == nil ? true : UserDefaults.standard.bool(forKey: "one_ver_feed")
    }
    private(set) var feed: [Actividad] = []
    private(set) var cargandoFeed: Bool = false

    func cambiarMostrarMiActividad(_ si: Bool) {
        UserDefaults.standard.set(si, forKey: "one_mostrar_actividad")
        // Al apagarlo, lo que ya conté deja de verse.
        if !si, let nube { Task { @MainActor in await nube.borrarMiActividad() } }
    }
    func cambiarVerFeed(_ si: Bool) { UserDefaults.standard.set(si, forKey: "one_ver_feed") }

    /// Cuenta algo mío a mis amigos, si lo tengo permitido y tengo amigos.
    func contarActividad(_ tipo: String, _ texto: String, partidoId: String = "") {
        guard mostrarMiActividad, let nube, !esVisitante else { return }
        let amigos: [String] = Array((perfil.amigos ?? [:]).keys)
        guard !amigos.isEmpty else { return }
        let a = Actividad(id: UUID().uuidString, autorId: perfil.id, autorNombre: perfil.nombre, tipo: tipo, texto: String(texto.prefix(140)), partidoId: partidoId, fecha: Date())
        Task { @MainActor in await nube.publicarActividad(a, para: amigos) }
    }

    func cargarFeed() async {
        guard let nube, !esVisitante else { return }
        if feed.isEmpty { cargandoFeed = true }
        let lista = await nube.traerFeed()
        feed = Actividad.feed(lista, yo: perfil.id, bloqueados: Set((perfil.bloqueados ?? [:]).keys))
        cargandoFeed = false
    }

    /// Trae el partido de un amigo si no lo tengo. True si se puede abrir.
    func traerParaAbrir(_ id: String) async -> Bool {
        if partido(id) != nil { return true }
        guard let nube, let traido = try? await nube.traerPartido(id) else {
            aviso = "Ese partido ya no está disponible."
            return false
        }
        sueltos.append(traido)
        return true
    }

    /// Toca un emoji: lo pone, o lo saca si ya era el mío.
    func reaccionar(_ emoji: String, a actividad: Actividad) {
        guard puedeCambiar(), let nube, let i = feed.firstIndex(where: { $0.id == actividad.id }) else { return }
        let nuevo: String? = feed[i].reacciones[perfil.id] == emoji ? nil : emoji
        feed[i].reacciones[perfil.id] = nuevo
        Task { @MainActor in await nube.reaccionarActividad(actividad.id, emoji: nuevo) }
    }

    // MARK: Buscar jugadores

    /// Si aparezco en "Buscar jugadores". Si nunca lo elegí, sigue a "Disponible para reemplazos".
    var apareceEnBusqueda: Bool {
        UserDefaults.standard.object(forKey: "one_aparecer_busqueda") == nil ? Cerca.activado : UserDefaults.standard.bool(forKey: "one_aparecer_busqueda")
    }

    /// Lo prendo o apago desde Configurar.
    func cambiarApareceEnBusqueda(_ si: Bool) {
        UserDefaults.standard.set(si, forKey: "one_aparecer_busqueda")
        sincronizarDisponible()
    }

    /// Los puestos con los que aparezco: los de "Disponible para reemplazos" o, si no elegí, los de mi perfil.
    var puestosDisponible: [String] {
        let elegidos: [String] = Cerca.puestos.map { $0.rawValue }
        if !elegidos.isEmpty { return Array(elegidos.prefix(3)) }
        return Array(Set(perfil.puestos.values)).sorted().prefix(3).map { $0 }
    }

    /// Deja la nube igual que lo que elegí: aparezco (con mi casilla de hoy) o no.
    func sincronizarDisponible() {
        guard let nube, !esVisitante, !perfil.id.isEmpty else { return }
        let puestos = puestosDisponible
        let celda = Disponibles.celda(perfil.punto)
        let aparece = apareceEnBusqueda && !puestos.isEmpty
        Task { @MainActor in
            if aparece { await nube.publicarDisponible(celda: celda, puestos: puestos) } else { await nube.quitarDisponible() }
        }
    }

    /// Jugadores cerca de la cancha que juegan de lo que le falta al partido.
    /// Modo demo: los jugadores cerca, inventados.
    var demoCerca: [JugadorCerca] = []
    /// Modo demo: qué solapa de Avisos abrir.
    var solapaAvisosDemo: Int = -1
    /// Solo para grabar el reel: abre o cierra la ventana de encuestas del chat del grupo.
    var demoVerEncuesta: Bool = false

    func jugadoresCerca(_ partido: Partido) async -> [JugadorCerca] {
        guard let nube else { return demoCerca }
        let puestos = await nube.buscarDisponibles(celdas: Disponibles.celdasAlrededor(partido.lugar))
        let ids: [String] = Array(puestos.keys).filter { $0 != perfil.id && !bloqueado($0) }
        let perfiles = await nube.traerPerfiles(ids: ids)
        let bloqueadosIds = Set((perfil.bloqueados ?? [:]).keys)
        return Disponibles.filtrar(perfiles: perfiles, puestos: puestos, partido: partido, bloqueados: bloqueadosIds)
    }

    /// Invita a un jugador al partido. Devuelve nil si salió, o el motivo si no.
    func invitarCerca(_ partido: Partido, _ jugador: JugadorCerca) async -> String? {
        guard puedeCambiar(), let nube else { return "Necesitás una cuenta con internet para invitar." }
        let ok = await nube.invitarCerca(partidoId: partido.id, jugadorId: jugador.id, puesto: jugador.puesto.rawValue)
        guard ok else { return "No se pudo invitar a \(jugador.perfil.nombre). Puede que hoy ya haya recibido \(Disponibles.porDia) invitaciones o que haya dejado de aparecer." }
        if let indice = datos.partidos.firstIndex(where: { $0.id == partido.id }) {
            datos.partidos[indice].invitados[jugador.id] = jugador.puesto.rawValue
        }
        return nil
    }

    /// Partidos a los que me invitaron y todavía me puedo sumar.
    var invitacionesAPartidos: [Partido] {
        datos.partidos.filter { lugarParaMi($0) != nil && $0.invitados[perfil.id] != nil }.sorted { $0.fecha < $1.fecha }
    }

    /// Al cerrar sesión, este teléfono deja de recibir los avisos de la zona y los de sus alertas.
    func olvidarCerca() async {
        let antes = Cerca.anotados + Alertas.anotados
        guard !antes.isEmpty else { return }
        Cerca.anotados = []
        Alertas.anotados = []
        await nube?.anotarCerca([String](), antes: antes)
    }

    // MARK: Alertas guardadas

    /// Mis alertas ("avisame cuando aparezca un partido así").
    var alertas: [Alerta] = Alertas.guardadas

    /// Una alerta nueva con lo que está filtrando en el mapa y la zona que mira.
    func alertaDesdeFiltros() -> Alerta {
        let lugar = filtros.lugar
        var franja: String? = nil
        switch filtros.franja {
        case .manana: franja = "m"
        case .tarde: franja = "t"
        case .noche: franja = "n"
        case .cualquiera: franja = nil
        }
        var puesto: String? = filtros.posicion?.rawValue
        if puesto == nil && filtros.paraMi, let formato = filtros.formato { puesto = perfil.puesto(formato)?.rawValue }
        return Alerta(
            id: UUID().uuidString, formato: filtros.formato?.rawValue, dias: [], franja: franja, puesto: puesto,
            latitud: centro.latitud, longitud: centro.longitud, zona: lugar?.zona ?? perfil.zona
        )
    }

    func guardarAlerta(_ alerta: Alerta) {
        guard alertas.count < Alertas.maximo || alertas.contains(where: { $0.id == alerta.id }) else { return }
        if let i = alertas.firstIndex(where: { $0.id == alerta.id }) { alertas[i] = alerta } else { alertas.append(alerta) }
        Alertas.guardadas = alertas
        actualizarAlertas()
        Metricas.evento("alerta_guardada", ["formato": "\(alerta.formato ?? 0)"])
    }

    func borrarAlerta(_ id: String) {
        alertas.removeAll { $0.id == id }
        Alertas.guardadas = alertas
        actualizarAlertas()
    }

    /// Anota este teléfono en los temas de sus alertas y lo saca de los que ya no van. Se llama al entrar y al cambiarlas.
    func actualizarAlertas() {
        guard let nube, !esVisitante else { return }
        let antes = Alertas.anotados
        let nuevos = Alertas.temas(alertas)
        Alertas.anotados = nuevos
        Task { @MainActor in await nube.anotarCerca(nuevos, antes: antes) }
    }

    // MARK: Faltas y reputación

    /// Después de empezar, el organizador marca quién no fue.
    func puedoMarcarFaltas(_ partido: Partido) -> Bool {
        esMio(partido) && !partido.cancelado && partido.fecha < Date()
    }

    func noVino(_ partidoId: String, _ jugadorId: String) -> Bool {
        let lista = nube == nil ? faltasLocales : (faltasPorPartido[partidoId] ?? [])
        return lista.contains(where: { $0.partidoId == partidoId && $0.jugadorId == jugadorId && $0.tipo == .noVino })
    }

    func cargarFaltasDe(_ partidoId: String) async {
        guard let nube else { return }
        do {
            faltasPorPartido[partidoId] = try await nube.traerFaltasDe(partido: partidoId)
        } catch {
            logger.error("No se pudieron leer las faltas: \(error)")
        }
    }

    /// Marca o desmarca que alguien no fue.
    func alternarNoVino(_ partidoId: String, _ jugadorId: String) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoMarcarFaltas(partido), partido.aceptados[jugadorId] != nil else { return }
        let falta = Falta(partidoId: partidoId, jugadorId: jugadorId, tipo: .noVino, fecha: Date())
        let marcada = noVino(partidoId, jugadorId)
        if nube == nil {
            faltasLocales.removeAll(where: { $0.id == falta.id })
            if !marcada { faltasLocales.append(falta) }
            return
        }
        var lista = (faltasPorPartido[partidoId] ?? []).filter { $0.id != falta.id }
        if !marcada { lista.append(falta) }
        faltasPorPartido[partidoId] = lista
        nube?.enviar(marcada ? .bajaFalta(falta) : .falta(falta))
    }

    func reputacion(_ jugadorId: String) -> Reputacion? {
        if nube == nil { return Reputacion(faltasLocales.filter { $0.jugadorId == jugadorId }) }
        return reputaciones[jugadorId]
    }

    func cargarReputacion(_ jugadorId: String) async {
        guard let nube else { return }
        do {
            reputaciones[jugadorId] = Reputacion(try await nube.traerFaltas(jugadorId))
        } catch {
            logger.error("No se pudo leer la reputación: \(error)")
        }
    }

    // MARK: Sin leer y bienvenida

    /// Mensajes de otros que llegaron después de la última vez que abrí ese chat.
    func sinLeer(_ partidoId: String) -> Int {
        let desde = leidos[partidoId] ?? 0.0
        return mensajes(partidoId).filter { $0.autorId != perfil.id && $0.fecha.timeIntervalSince1970 > desde }.count
    }

    var chatsSinLeer: Int { conChat.reduce(0) { $0 + sinLeer($1.id) } }

    /// El número rojo de la pestaña Avisos.
    var avisosPendientes: Int { pedidosPorResponder.count + chatsSinLeer + cambiados.count }

    // MARK: Cambios en partidos donde juego

    private func firma(_ partido: Partido) -> String {
        "\(Int(partido.fecha.timeIntervalSince1970))|\(partido.direccion)"
    }

    /// Partidos donde juego o pedí lugar a los que el organizador les cambió la fecha o la cancha.
    var cambiados: [Partido] {
        unidos.filter { !$0.cancelado && vistos[$0.id] != nil && vistos[$0.id] != firma($0) }
    }

    /// La primera vez que veo un partido, me acuerdo de cómo era.
    private func recordarPartidos() {
        var nuevo = false
        for partido in unidos where vistos[partido.id] == nil {
            vistos[partido.id] = firma(partido)
            nuevo = true
        }
        if nuevo { guardarVistos() }
    }

    /// Ya vi el cambio: deja de avisarse.
    func marcarVisto(_ partidoId: String) {
        guard let partido = partido(partidoId), vistos[partidoId] != nil, vistos[partidoId] != firma(partido) else { return }
        vistos[partidoId] = firma(partido)
        guardarVistos()
    }

    private func guardarVistos() {
        if let data = try? JSONEncoder().encode(vistos), let texto = String(data: data, encoding: .utf8) {
            UserDefaults.standard.set(texto, forKey: "one_vistos")
        }
    }

    private static func leerVistos() -> [String: String] {
        guard let texto = UserDefaults.standard.string(forKey: "one_vistos"), let data = texto.data(using: .utf8),
              let vistos = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return vistos
    }

    // MARK: Recordatorios

    // Los últimos que se agendaron, para no rehacerlos si nada cambió.
    private var agendados: [Recordatorio] = []

    /// Vuelve a agendar los recordatorios si cambiaron mis partidos.
    func agendarRecordatorios(forzar: Bool = false) {
        var nuevos = Recordatorios.para(datos.partidos, yo: perfil.id)
        if let racha = Recordatorios.racha(estadisticas, partidos: datos.partidos, yo: perfil.id) {
            nuevos.append(racha)
        } else {
            // Sin racha que cuidar: los partidos de esta semana en mi zona, el jueves al mediodía.
            let semana = Estadisticas.semana(Date())
            let cerca = disponibles().filter { Estadisticas.semana($0.fecha) == semana && distancia($0) <= Double(perfil.radioKm) }.count
            if let aviso = Recordatorios.semana(cerca: cerca, partidos: datos.partidos, yo: perfil.id) { nuevos.append(aviso) }
        }
        guard forzar || nuevos != agendados else { return }
        agendados = nuevos
        Task { @MainActor in await Recordatorios.programar(nuevos) }
    }

    // MARK: Clima

    func cargarClima(_ partido: Partido) async {
        guard climas[partido.id] == nil, let clima = await Clima.traer(partido.lugar, partido.fecha) else { return }
        climas[partido.id] = clima
    }

    func marcarLeido(_ partidoId: String) {
        let ultimo = mensajes(partidoId).last?.fecha.timeIntervalSince1970 ?? Date().timeIntervalSince1970
        guard ultimo > (leidos[partidoId] ?? 0.0) else { return }
        leidos[partidoId] = ultimo
        if let data = try? JSONEncoder().encode(leidos), let texto = String(data: data, encoding: .utf8) {
            UserDefaults.standard.set(texto, forKey: "one_leidos")
        }
    }

    private static func leerLeidos() -> [String: Double] {
        guard let texto = UserDefaults.standard.string(forKey: "one_leidos"), let data = texto.data(using: .utf8),
              let leidos = try? JSONDecoder().decode([String: Double].self, from: data) else { return [:] }
        return leidos
    }

    /// La pantalla de bienvenida se muestra una sola vez por teléfono.
    var mostrarBienvenida: Bool = !UserDefaults.standard.bool(forKey: "one_bienvenida")

    func cerrarBienvenida() {
        mostrarBienvenida = false
        UserDefaults.standard.set(true, forKey: "one_bienvenida")
        // Quien recién vio la guía ya conoce todo: no le mostramos novedades de esta versión.
        UserDefaults.standard.set(Novedades.instalada, forKey: "one_version_vista")
        novedades = []
    }

    /// Lo nuevo desde la última versión que se abrió. Vacío si no hay nada o si es la primera vez.
    var novedades: [LoNuevo] = Tienda.novedadesPendientes()

    private static func novedadesPendientes() -> [LoNuevo] {
        let defaults = UserDefaults.standard
        // Primera vez: sale la guía, no las novedades.
        guard defaults.bool(forKey: "one_bienvenida") else { return [] }
        // Si nunca se anotó la versión vista, venía de antes de que existieran las novedades: la 13.
        let vista = defaults.object(forKey: "one_version_vista") == nil ? 13 : defaults.integer(forKey: "one_version_vista")
        return Novedades.desde(vista, hasta: Novedades.instalada)
    }

    func cerrarNovedades() {
        novedades = []
        UserDefaults.standard.set(Novedades.instalada, forKey: "one_version_vista")
    }

    // MARK: Invitaciones y chat del torneo

    /// Soy capitán de un equipo de ese torneo que todavía tiene lugar.
    func puedoInvitar(_ torneo: Torneo) -> Bool {
        guard torneo.estado == .inscripcion, let equipo = equipos(torneo.id).first(where: { $0.id == perfil.id }) else { return false }
        return jugadores(equipo).count < cupoEquipo(torneo)
    }

    func yaInvite(_ torneoId: String, _ jugadorId: String) -> Bool {
        (invitacionesEnviadas[torneoId] ?? []).contains(where: { $0.jugador == jugadorId })
    }

    /// Invitaciones que me hicieron, de equipos que siguen existiendo.
    func invitacionesParaMi(_ torneoId: String) -> [Invitacion] {
        let ids = equipos(torneoId).map { $0.id }
        return (invitacionesRecibidas[torneoId] ?? []).filter { ids.contains($0.equipo) && !bloqueado($0.equipo) }
    }

    func invitar(_ torneoId: String, _ suelto: Inscripto) {
        guard puedeCambiar(), let torneo = torneo(torneoId), puedoInvitar(torneo), suelto.equipo.isEmpty, !yaInvite(torneoId, suelto.id) else { return }
        let invitacion = Invitacion(torneoId: torneoId, equipo: perfil.id, jugador: suelto.id, nombreEquipo: nombreEquipo(torneoId, perfil.id))
        invitacionesEnviadas[torneoId] = (invitacionesEnviadas[torneoId] ?? []) + [invitacion]
        nube?.enviar(.invitacion(invitacion))
    }

    /// Aceptar me pasa a ese equipo; en los dos casos la invitación se borra.
    func responderInvitacion(_ invitacion: Invitacion, aceptar: Bool) {
        guard puedeCambiar() else { return }
        if aceptar { sumarme(invitacion.torneoId, a: invitacion.equipo) }
        invitacionesRecibidas[invitacion.torneoId] = (invitacionesRecibidas[invitacion.torneoId] ?? []).filter { $0.id != invitacion.id }
        nube?.enviar(.bajaInvitacion(invitacion))
    }

    /// Chatean quien organiza y los anotados.
    func puedeChatearTorneo(_ torneo: Torneo) -> Bool {
        torneo.estado != .cancelado && (esOrganizador(torneo) || miInscripcion(torneo.id) != nil)
    }

    func abrirChatTorneo(_ id: String) { nube?.seguirChatTorneo(id) }
    func cerrarChatTorneo(_ id: String) { nube?.dejarChatTorneo(id) }

    func mensajesTorneo(_ torneoId: String) -> [Mensaje] {
        (mensajesPorTorneo[torneoId] ?? []).filter { !bloqueado($0.autorId) }.sorted { $0.fecha < $1.fecha }
    }

    func enviarTorneo(_ texto: String, a torneoId: String) {
        guard puedeCambiar() else { return }
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        guard !limpio.isEmpty, let torneo = torneo(torneoId), puedeChatearTorneo(torneo) else { return }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        let mensaje = Mensaje(id: UUID().uuidString, partidoId: "torneo:" + torneoId, autorId: perfil.id, autorNombre: perfil.nombre, texto: limpio, fecha: Date())
        mensajesPorTorneo[torneoId] = (mensajesPorTorneo[torneoId] ?? []) + [mensaje]
        nube?.enviar(.mensajeTorneo(torneoId, mensaje))
    }

    // MARK: Pagar y reportar problemas

    /// Partidos en los que ya avisé que pagué (en este teléfono), para no avisar dos veces.
    private(set) var pagosAvisados: Set<String> = Set((UserDefaults.standard.string(forKey: "one_pagos_avisados") ?? "").split(separator: ",").map { String($0) })

    /// Puedo avisar que pagué: juego, hay precio y quien organiza todavía no lo marcó.
    func puedoAvisarPago(_ partido: Partido) -> Bool {
        !esVisitante && juego(partido) && !esMio(partido) && partido.precio > 0 && partido.pagaron[perfil.id] != true && !partido.cancelado
    }

    /// "Ya le pagué": le llega un aviso a quien organiza para que lo marque.
    func avisarPago(_ partidoId: String) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoAvisarPago(partido), !pagosAvisados.contains(partidoId) else { return }
        pagosAvisados.insert(partidoId)
        UserDefaults.standard.set(pagosAvisados.sorted().joined(separator: ","), forKey: "one_pagos_avisados")
        guardar(.yaPague(partidoId))
        Metricas.evento("aviso_pago")
    }

    /// Manda un problema a quien hace la app. Devuelve false si no se pudo.
    @discardableResult func reportarProblema(_ texto: String) -> Bool {
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(1000))
        guard !limpio.isEmpty, puedeCambiar() else { return false }
        let problema = Problema(id: UUID().uuidString, autorId: perfil.id, texto: limpio, version: Novedades.instalada, plataforma: Problema.plataformaActual, sistema: Problema.sistemaActual, fecha: Date())
        guardar(.problema(problema))
        Metricas.evento("reporto_problema")
        return true
    }

    // MARK: ¿Venís?, lista de espera, equipos, pagos y figura

    /// Juego en este partido (no lo organizo).
    func juego(_ partido: Partido) -> Bool { partido.aceptados[perfil.id] != nil }

    /// "¿Venís?": se pregunta desde 48 horas antes a los aceptados que no confirmaron.
    func debeConfirmar(_ partido: Partido, ahora: Date = Date()) -> Bool {
        juego(partido) && !partido.cancelado && partido.confirmados[perfil.id] != true
            && partido.fecha > ahora && partido.horasParaEmpezar(ahora) <= 48.0
    }

    func confirmar(_ partidoId: String) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), juego(datos.partidos[indice]) else { return }
        datos.partidos[indice].confirmados[perfil.id] = true
        guardar(.confirmo(partidoId))
        agendarRecordatorios(forzar: true)
    }

    /// Check-in: desde 45 minutos antes hasta una hora después de que empieza, si juego u organizo.
    func puedeLlegar(_ partido: Partido, ahora: Date = Date()) -> Bool {
        let minutos = partido.fecha.timeIntervalSince(ahora) / 60.0
        return (juego(partido) || partido.organizadorId == perfil.id) && !partido.cancelado
            && partido.llegaron[perfil.id] != true && minutos <= 45.0 && minutos >= -60.0
    }

    /// Para quien organiza, cerca de la hora: los que juegan y todavía no hicieron check-in.
    func faltanLlegar(_ partido: Partido, ahora: Date = Date()) -> [Persona]? {
        let minutos = partido.fecha.timeIntervalSince(ahora) / 60.0
        guard esMio(partido), !partido.cancelado, minutos <= 30.0, minutos >= -30.0 else { return nil }
        return jugadoresDe(partido).filter { $0.id != perfil.id && partido.llegaron[$0.id] != true }
    }

    /// A cuántos metros de la cancha se acepta el check-in.
    static let metrosCheckIn = 500.0

    /// "Llegué": revisa que esté cerca de la cancha y lo anota. Devuelve un mensaje si no se pudo.
    func llegue(_ partidoId: String, desde punto: Coordenada) -> String? {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), puedeLlegar(datos.partidos[indice]) else { return "Ahora no se puede hacer check-in en este partido." }
        let metros = datos.partidos[indice].lugar.distancia(a: punto) * 1000.0
        guard metros <= Tienda.metrosCheckIn else { return "Estás a \(Int(metros / 100.0) * 100) m de la cancha. Hacé check-in cuando llegues." }
        datos.partidos[indice].llegaron[perfil.id] = true
        guardar(.llegue(partidoId))
        return nil
    }

    /// Suplente: pidió un puesto que ya está lleno.
    func esSuplente(_ solicitud: Solicitud) -> Bool {
        guard solicitud.estado == .pendiente, let partido = partido(solicitud.partidoId) else { return false }
        return libres(partido, solicitud.posicion) == 0
    }

    /// Me guardaron un lugar o me invitaron, y todavía no estoy: el puesto, si puedo sumarme.
    func lugarParaMi(_ partido: Partido) -> Posicion? {
        guard !partido.cancelado, partido.fecha > Date(), !esMio(partido), partido.aceptados[perfil.id] == nil, miSolicitud(partido.id) == nil else { return nil }
        if let puesto = partido.reservados[perfil.id] { return Posicion(rawValue: puesto) }
        if let puesto = partido.invitados[perfil.id], let posicion = Posicion(rawValue: puesto), libres(partido, posicion) > 0 { return posicion }
        return nil
    }

    /// Me sumo directo al lugar que me guardaron o al que me invitaron.
    func sumarme(_ partidoId: String) {
        guard puedeCambiar(), let partido = partido(partidoId), let puesto = lugarParaMi(partido) else { return }
        let solicitud = Solicitud(id: "\(partidoId)_\(perfil.id)", partidoId: partidoId, organizadorId: partido.organizadorId, jugadorId: perfil.id, jugadorNombre: perfil.nombre, posicion: puesto, estado: .aceptada)
        datos.solicitudes.append(solicitud)
        if let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }) {
            datos.partidos[indice].aceptados[perfil.id] = puesto.rawValue
        }
        guardar(.meSumo(solicitud))
        if !partido.privado && partido.grupoId.isEmpty {
            contarActividad("sumo", "se sumó a un partido el \(Fechas.dia(partido.fecha)) en \(partido.direccion)", partidoId: partidoId)
        }
    }

    /// Partidos donde me guardaron un lugar o me invitaron, para avisarme.
    var meInvitaron: [Partido] {
        datos.partidos.filter { lugarParaMi($0) != nil }.sorted { $0.fecha < $1.fecha }
    }

    /// Quien organiza marca o desmarca que alguien pagó.
    func alternarPago(_ partidoId: String, _ jugadorId: String) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        var pagos = datos.partidos[indice].pagaron
        pagos[jugadorId] = pagos[jugadorId] == true ? nil : true
        datos.partidos[indice].pagaron = pagos
        guardar(.pagos(partidoId, pagos))
    }

    /// Todos los que juegan, quien organiza incluido si juega: id -> puesto.
    func plantel(_ partido: Partido) -> [String: String] {
        var lista = partido.aceptados
        if !partido.puestoOrganizador.isEmpty { lista[partido.organizadorId] = partido.puestoOrganizador }
        return lista
    }

    /// Arma (o vuelve a armar) dos equipos parejos con los que juegan.
    func armarEquipos(_ partidoId: String) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        let partido = datos.partidos[indice]
        // Cuánto rinde cada uno: su nota de calificaciones (de 10 a 100) si ya tiene 3 o más,
        // y los votos de figura de este partido como desempate.
        var puntos: [String: Int] = [:]
        for id in plantel(partido).keys {
            if let notas = notasPorJugador[id], notas.visible { puntos[id] = Int((notas.general * 10.0).rounded()) }
        }
        for voto in votosPorPartido[partidoId] ?? [] { puntos[voto.elegido] = (puntos[voto.elegido] ?? 0) + 1 }
        let equipos = EquiposParejos.armar(plantel(partido), puntos: puntos)
        datos.partidos[indice].equipos = equipos
        guardar(.equipos(partidoId, equipos))
    }

    /// Se vota hasta 7 días después, entre los que jugaron.
    func puedoVotar(_ partido: Partido, ahora: Date = Date()) -> Bool {
        guard !partido.cancelado, partido.fecha < ahora, ahora.timeIntervalSince(partido.fecha) < Voto.dias * 86400.0 else { return false }
        return plantel(partido)[perfil.id] != nil || esMio(partido)
    }

    func cargarVotos(_ partidoId: String) async {
        guard let nube else { return }
        if let lista = try? await nube.traerVotos(partidoId) { votosPorPartido[partidoId] = lista }
    }

    func miVoto(_ partidoId: String) -> String? {
        votosPorPartido[partidoId]?.first(where: { $0.votante == perfil.id })?.elegido
    }

    func votosDe(_ partidoId: String, _ jugadorId: String) -> Int {
        (votosPorPartido[partidoId] ?? []).filter { $0.elegido == jugadorId }.count
    }

    /// La figura: el más votado, si hay votos.
    func figura(_ partido: Partido) -> String? {
        var mejor: String? = nil
        var votos = 0
        for id in plantel(partido).keys.sorted() {
            let n = votosDe(partido.id, id)
            if n > votos {
                votos = n
                mejor = id
            }
        }
        return mejor
    }

    // MARK: Calificar a los compañeros

    /// Se califica hasta 48 horas después del partido, si jugué.
    func puedoCalificar(_ partido: Partido, ahora: Date = Date()) -> Bool {
        guard !esVisitante, !partido.cancelado, partido.fecha < ahora, ahora.timeIntervalSince(partido.fecha) < Calificacion.horas * 3600.0 else { return false }
        return plantel(partido)[perfil.id] != nil
    }

    /// Los compañeros que todavía no califiqué.
    func porCalificar(_ partido: Partido) -> [Persona] {
        let hechos = calificadosPorPartido[partido.id] ?? Set<String>()
        return jugadoresDe(partido).filter { $0.id != perfil.id && !hechos.contains($0.id) && plantel(partido)[$0.id] != nil }
    }

    func cargarMisCalificaciones(_ partidoId: String) async {
        guard let nube, !esVisitante else { return }
        if let lista = try? await nube.traerMisCalificaciones(partidoId, yo: perfil.id) {
            calificadosPorPartido[partidoId] = Set<String>(lista)
        }
    }

    /// medios: aspecto -> nota en medios puntos (2 a 20). Una sola vez por compañero y partido.
    func calificar(_ partidoId: String, _ elegido: String, medios: [String: Int], etiquetas: [String]) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoCalificar(partido), elegido != perfil.id, plantel(partido)[elegido] != nil,
              !(calificadosPorPartido[partidoId]?.contains(elegido) ?? false) else { return }
        var limpias: [String: Int] = [:]
        for aspecto in Aspecto.allCases { limpias[aspecto.rawValue] = max(2, min(20, medios[aspecto.rawValue] ?? 12)) }
        let validas = etiquetas.filter { Calificacion.etiquetasPosibles.contains($0) }
        let calificacion = Calificacion(partidoId: partidoId, votante: perfil.id, elegido: elegido, medios: limpias, etiquetas: Array(validas.prefix(3)), fecha: Date())
        var hechos = calificadosPorPartido[partidoId] ?? Set<String>()
        hechos.insert(elegido)
        calificadosPorPartido[partidoId] = hechos
        guardar(.calificacion(calificacion))
        Metricas.evento("califico", ["etiquetas": "\(validas.count)"])
    }

    /// Trae las notas de los que juegan que todavía no tengo (para armar equipos parejos).
    func cargarNotasDelPlantel(_ partidoId: String) async {
        guard let partido = partido(partidoId) else { return }
        for id in plantel(partido).keys where notasPorJugador[id] == nil { await cargarNotas(id) }
    }

    func cargarNotas(_ jugadorId: String) async {
        guard let nube else { return }
        if let notas = try? await nube.traerNotas(jugadorId) { notasPorJugador[jugadorId] = notas }
    }

    func votarFigura(_ partidoId: String, _ elegido: String) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoVotar(partido), elegido != perfil.id, plantel(partido)[elegido] != nil else { return }
        let voto = Voto(partidoId: partidoId, votante: perfil.id, elegido: elegido)
        var lista = (votosPorPartido[partidoId] ?? []).filter { $0.votante != perfil.id }
        lista.append(voto)
        votosPorPartido[partidoId] = lista
        guardar(.figura(voto))
    }

    /// Mis números para el perfil.
    var estadisticas: Estadisticas {
        var numeros = Estadisticas.calcular(datos.partidos, yo: perfil.id)
        numeros.votosFigura = misVotosFigura ?? 0
        return numeros
    }

    /// Mis últimos 30 días.
    var resumenMes: ResumenMes {
        var goles: [String: [String: Int]] = [:]
        for (id, cargado) in resultados { goles[id] = cargado.resultado.goles }
        return ResumenMes.calcular(datos.partidos, goles: goles, yo: perfil.id)
    }

    /// Trae los resultados de mis partidos del último mes, para contar goles.
    /// Momento de la última vez que se trajo lo del perfil.
    private var perfilRefrescado: Date = Date.distantPast

    /// Resultados del mes, reputación y amigos traídos. Si se hizo hace menos de un minuto, no hace nada.
    func refrescarPerfil() async {
        guard Date().timeIntervalSince(perfilRefrescado) > 60.0 else { return }
        perfilRefrescado = Date()
        await cargarResultadosDelMes()
        await cargarReputacion(perfil.id)
        await actualizarTraidos()
    }

    func cargarResultadosDelMes() async {
        let desde = Date().addingTimeInterval(-ResumenMes.dias * 86400.0)
        let mios = datos.partidos.filter { !$0.cancelado && $0.fecha < Date() && $0.fecha > desde && (juego($0) || (esMio($0) && !$0.puestoOrganizador.isEmpty)) }
        await cargarResultados(mios.prefix(20).map { $0.id })
    }

    /// Nombre de alguien con quien jugué, buscándolo en los partidos.
    func nombreDe(_ id: String) -> String {
        if let n = jugador(id)?.nombre { return n }
        if let p = datos.partidos.first(where: { $0.organizadorId == id }) { return p.organizadorNombre }
        return datos.solicitudes.first(where: { $0.jugadorId == id })?.jugadorNombre ?? "un compañero"
    }

    /// Números de otros jugadores, para su perfil (id -> estadísticas).
    var fichasJugador: [String: Estadisticas] = [:]
    /// Perfil de jugador que se pidió abrir desde cualquier pantalla (RaizView lo abre y lo vacía).
    var jugadorPedido: Persona? = nil

    func verJugador(_ id: String, nombre: String) { jugadorPedido = Persona(id: id, nombre: nombre) }

    /// Los números de cualquiera: los míos, o los que se trajeron de la nube.
    func estadisticasDe(_ id: String) -> Estadisticas? {
        if id == perfil.id { return estadisticas }
        if nube == nil { return Estadisticas.calcular(datos.partidos, yo: id) }
        return fichasJugador[id]
    }

    /// Trae lo que hace falta para el perfil de otro jugador: datos, reputación y números.
    func cargarFichaJugador(_ id: String) async {
        if jugador(id) == nil { nube?.traerJugador(id) }
        await cargarReputacion(id)
        guard let nube else { return }
        do {
            var e = Estadisticas.calcular(try await nube.traerPartidosDe(id), yo: id)
            e.votosFigura = (try? await nube.traerVotosRecibidos(id)) ?? 0
            fichasJugador[id] = e
        } catch {
            logger.error("No se pudieron traer los números del jugador: \(error)")
        }
    }

    /// Mis logros, con su progreso.
    var logros: [Logro] {
        Logros.calcular(estadisticas, amigos: amigos.count, puntosFaltas: reputacion(perfil.id)?.puntos ?? 0, traidos: traidos)
    }

    /// Cuántos entraron a One con mi link (para el logro Embajador).
    private(set) var traidos: Int = 0

    // MARK: Canchas favoritas (se guardan en el teléfono)

    /// Las canchas guardadas, por nombre simplificado ("la canchita palermo").
    private(set) var favoritas: Set<String> = Set((UserDefaults.standard.string(forKey: "one_canchas_favoritas") ?? "").split(separator: "|").map { String($0) })

    static func claveCancha(_ direccion: String) -> String {
        Localidades.simple(direccion).trimmingCharacters(in: .whitespaces)
    }

    func esFavorita(_ partido: Partido) -> Bool {
        favoritas.contains(Tienda.claveCancha(partido.direccion))
    }

    func cambiarFavorita(_ partido: Partido) {
        let clave = Tienda.claveCancha(partido.direccion)
        guard !clave.isEmpty else { return }
        var nuevas = favoritas
        if nuevas.contains(clave) { nuevas.remove(clave) } else { nuevas.insert(clave) }
        favoritas = nuevas
        UserDefaults.standard.set(nuevas.sorted().joined(separator: "|"), forKey: "one_canchas_favoritas")
    }

    /// Amigos que hay que traer para el premio.
    static let metaInvitados = 3

    /// Premio de Embajador: con 3 amigos que entraron por mi link, mi carta es dorada.
    var cartaDorada: Bool { traidos >= Tienda.metaInvitados }

    func actualizarTraidos() async {
        guard let nube else { return }
        traidos = await nube.contarReferidos()
    }

    /// Logros completos que ya se festejaron (se guardan en el teléfono).
    var logrosVistos: Set<String> = Set((UserDefaults.standard.string(forKey: "one_logros") ?? "").split(separator: ",").map { String($0) })

    /// Marca como festejados los logros completos de ahora.
    func festejarLogros() {
        let completos = logros.filter { $0.completo }.map { $0.id }
        let todos = logrosVistos.union(completos)
        guard todos != logrosVistos else { return }
        // Logros nuevos, al feed (si ya había festejado alguno antes: así no se cuentan todos de golpe la primera vez).
        if !logrosVistos.isEmpty {
            for logro in logros where logro.completo && !logrosVistos.contains(logro.id) {
                contarActividad("logro", "consiguió el logro \(logro.nombre)")
            }
        }
        logrosVistos = todos
        UserDefaults.standard.set(todos.sorted().joined(separator: ","), forKey: "one_logros")
    }

    func cargarEstadisticas() async {
        guard let nube else { return }
        if let n = try? await nube.traerVotosRecibidos(perfil.id) { misVotosFigura = n }
    }

    // MARK: Resultado e historial

    /// Se carga desde que empieza hasta 7 días después.
    func puedoCargarResultado(_ partido: Partido, ahora: Date = Date()) -> Bool {
        esMio(partido) && !partido.cancelado && partido.fecha < ahora && ahora.timeIntervalSince(partido.fecha) < Voto.dias * 86400.0
    }

    /// Valida quien jugó y no organiza.
    func puedoValidar(_ partido: Partido) -> Bool {
        !partido.cancelado && partido.fecha < Date() && juego(partido) && resultados[partido.id] != nil
    }

    func cargarResultado(_ partidoId: String) async {
        guard let nube else { return }
        if let cargado = try? await nube.traerResultado(partidoId) { resultados[partidoId] = cargado }
    }

    /// Trae varios resultados y los guarda todos juntos: así la pantalla se redibuja una sola vez y no una por partido
    /// (en Android, muchas actualizaciones seguidas trababan el perfil).
    func cargarResultados(_ ids: [String]) async {
        guard let nube else { return }
        let faltan = ids.filter { resultados[$0] == nil }
        guard !faltan.isEmpty else { return }
        var nuevos: [String: ResultadoCargado] = [:]
        for id in faltan {
            if let cargado = try? await nube.traerResultado(id) { nuevos[id] = cargado }
        }
        guard !nuevos.isEmpty else { return }
        var todos = resultados
        for (id, r) in nuevos { todos[id] = r }
        resultados = todos
    }

    /// Quien organiza guarda (o corrige) el resultado. Cada corrección pide validar de nuevo.
    func guardarResultado(_ partidoId: String, golesA: Int, golesB: Int, goles: [String: Int], comentario: String) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoCargarResultado(partido) else { return }
        let texto = String(comentario.trimmingCharacters(in: .whitespacesAndNewlines).prefix(300))
        if Moderacion.ofensivo(texto) {
            aviso = Moderacion.aviso
            return
        }
        // Solo goles de los que jugaron, y entre 0 y 30.
        let plantel = plantel(partido)
        var limpios: [String: Int] = [:]
        for (id, n) in goles where plantel[id] != nil && n > 0 { limpios[id] = min(n, 30) }
        let version = (resultados[partidoId]?.resultado.version ?? 0) + 1
        let resultado = Resultado(partidoId: partidoId, golesA: max(0, min(golesA, 99)), golesB: max(0, min(golesB, 99)), goles: limpios, comentario: texto, version: version)
        resultados[partidoId] = ResultadoCargado(resultado: resultado, validaciones: [])
        guardar(.resultado(resultado))
    }

    /// "Fui y es correcto" o "no es así".
    func validar(_ partidoId: String, deAcuerdo: Bool) {
        guard puedeCambiar(), let partido = partido(partidoId), puedoValidar(partido), var cargado = resultados[partidoId] else { return }
        let validacion = Validacion(jugadorId: perfil.id, deAcuerdo: deAcuerdo, version: cargado.resultado.version)
        cargado.validaciones = cargado.validaciones.filter { $0.jugadorId != perfil.id } + [validacion]
        resultados[partidoId] = cargado
        guardar(.validacion(partidoId, validacion))
    }

    func miValidacion(_ partidoId: String) -> Validacion? {
        guard let cargado = resultados[partidoId] else { return nil }
        return cargado.validaciones.first(where: { $0.jugadorId == perfil.id && $0.version == cargado.resultado.version })
    }

    /// Partidos que ya jugué u organicé, del más nuevo al más viejo.
    var historial: [Partido] {
        datos.partidos.filter { !$0.cancelado && $0.fecha < Date() && (esMio($0) || juego($0)) }.sorted { $0.fecha > $1.fecha }
    }

    /// Nombre de cualquiera que jugó ese partido.
    func nombreEn(_ partido: Partido, _ id: String) -> String {
        jugadoresDe(partido).first(where: { $0.id == id })?.nombre ?? "Jugador"
    }

    // MARK: Vs entre dos organizadores

    /// Partidos de otros organizadores con los que puedo jugar vs: mismo formato, mismo día y sin rival.
    func rivalesPosibles(_ partido: Partido) -> [Partido] {
        datos.partidos.filter { otro in
            otro.id != partido.id && otro.organizadorId != perfil.id && !otro.cancelado && !otro.esVs
                && otro.formato == partido.formato && otro.fecha > Date()
                && Calendar.current.isDate(otro.fecha, inSameDayAs: partido.fecha)
                && !bloqueado(otro.organizadorId)
        }.sorted { distanciaEntre($0, partido) < distanciaEntre($1, partido) }
    }

    private func distanciaEntre(_ a: Partido, _ b: Partido) -> Double { a.lugar.distancia(a: b.lugar) }

    /// Desafío a otro partido: el mío queda apuntando al suyo, y le llega el aviso.
    func desafiar(_ partidoId: String, a rivalId: String, equipo: String) {
        guard puedeCambiar(), let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        let nombre = String(equipo.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30))
        let limpio = nombre.isEmpty ? String(perfil.nombre.prefix(24)) + " FC" : nombre
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        datos.partidos[indice].vsId = rivalId
        datos.partidos[indice].equipo = String(limpio)
        guardar(.vinculo(partidoId, rivalId, String(limpio)))
    }

    /// Partidos que desafiaron al mío y todavía no acepté.
    func desafiosA(_ partido: Partido) -> [Partido] {
        guard esMio(partido), !partido.esVs else { return [] }
        return datos.partidos.filter { $0.vsId == partido.id && !$0.cancelado }
    }

    /// Acepto el desafío: mi partido apunta al suyo y quedan enlazados.
    func aceptarDesafio(_ partidoId: String, de rivalId: String, equipo: String) {
        desafiar(partidoId, a: rivalId, equipo: equipo)
    }

    /// El rival quedó enlazado de los dos lados.
    func vsConfirmado(_ partido: Partido) -> Bool {
        guard let otro = rival(partido) else { return false }
        return otro.vsId == partido.id
    }

    // MARK: Grupos fijos

    func grupo(_ id: String) -> Grupo? { grupos.first(where: { $0.id == id }) }

    func esDueno(_ grupo: Grupo) -> Bool { grupo.duenoId == perfil.id }

    /// Crea un grupo con algunos de mis amigos. Devuelve su id.
    @discardableResult func crearGrupo(_ nombre: String, con amigos: [Persona]) -> String? {
        guard puedeCambiar() else { return nil }
        let limpio = String(nombre.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40))
        guard !limpio.isEmpty else { return nil }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return nil
        }
        // Los amigos quedan invitados: entran solo si aceptan.
        var invitados: [String: String] = [:]
        for amigo in amigos.prefix(Grupo.maximo - 1) { invitados[amigo.id] = String(amigo.nombre.prefix(40)) }
        let grupo = Grupo(id: UUID().uuidString, nombre: limpio, duenoId: perfil.id, miembros: [perfil.id: String(perfil.nombre.prefix(40))], invitados: invitados)
        grupos = (grupos + [grupo]).sorted { $0.nombre < $1.nombre }
        guardar(.grupo(grupo))
        return grupo.id
    }

    /// Quien lo creó saca a alguien, retira una invitación o invita (entra si acepta).
    func alternarEnGrupo(_ grupoId: String, _ persona: Persona) {
        guard puedeCambiar(), let indice = grupos.firstIndex(where: { $0.id == grupoId }), esDueno(grupos[indice]), persona.id != perfil.id else { return }
        if grupos[indice].miembros[persona.id] != nil {
            grupos[indice].miembros[persona.id] = nil
            guardar(.sacarDeGrupo(grupoId, persona.id))
        } else if grupos[indice].invitados[persona.id] != nil {
            grupos[indice].invitados[persona.id] = nil
            guardar(.desinvitarGrupo(grupoId, persona.id))
        } else if grupos[indice].miembros.count + grupos[indice].invitados.count < Grupo.maximo {
            grupos[indice].invitados[persona.id] = String(persona.nombre.prefix(40))
            guardar(.invitarGrupo(grupoId, persona))
        }
    }

    /// Me invitaron: entro con mi nombre, o rechazo.
    func responderGrupo(_ grupoId: String, acepto: Bool) {
        guard puedeCambiar(), let grupo = gruposInvitado.first(where: { $0.id == grupoId }) else { return }
        gruposInvitado.removeAll(where: { $0.id == grupoId })
        if acepto {
            var nuevo = grupo
            nuevo.invitados[perfil.id] = nil
            nuevo.miembros[perfil.id] = String(perfil.nombre.prefix(40))
            grupos = (grupos + [nuevo]).sorted { $0.nombre < $1.nombre }
            guardar(.aceptarGrupo(grupoId, perfil.nombre))
        } else {
            guardar(.rechazarGrupo(grupoId))
        }
    }

    /// Quien lo creó lo borra; los demás se van.
    func dejarGrupo(_ grupoId: String) {
        guard puedeCambiar(), let grupo = grupo(grupoId) else { return }
        grupos.removeAll(where: { $0.id == grupoId })
        guardar(esDueno(grupo) ? .bajaGrupo(grupoId) : .salirGrupo(grupoId))
    }

    func abrirChatGrupo(_ id: String) { nube?.seguirChatGrupo(id) }
    func cerrarChatGrupo(_ id: String) { nube?.dejarChatGrupo(id) }

    func mensajesGrupo(_ grupoId: String) -> [Mensaje] {
        (mensajesPorGrupo[grupoId] ?? []).filter { !bloqueado($0.autorId) }.sorted { $0.fecha < $1.fecha }
    }

    // MARK: Administración (bots)

    private(set) var soyAdmin: Bool = false
    private(set) var cuentas: [Perfil] = []
    private(set) var sospechas: [String: Sospecha] = [:]

    func revisarAdmin() async {
        guard let nube, !esVisitante else { return }
        soyAdmin = await nube.soyAdmin()
    }

    func cargarCuentas() async {
        guard let nube, soyAdmin else { return }
        if let lista = try? await nube.traerPerfiles() { cuentas = lista }
        if let marcadas = try? await nube.traerSospechas() {
            var mapa: [String: Sospecha] = [:]
            for s in marcadas { mapa[s.id] = s }
            sospechas = mapa
        }
    }

    /// Marca (o desmarca) una cuenta como bot. Queda anotada para revisarla o borrarla después.
    func marcarBot(_ perfil: Perfil, _ marcar: Bool) {
        guard let nube, soyAdmin else { return }
        let motivo = Admin.senales(perfil).joined(separator: ", ")
        if marcar { sospechas[perfil.id] = Sospecha(id: perfil.id, motivo: motivo, fecha: Date()) } else { sospechas[perfil.id] = nil }
        Task { @MainActor in
            do { try await nube.marcarSospecha(perfil.id, motivo: motivo, marcar: marcar) } catch { aviso = "No se pudo guardar la marca." }
        }
    }

    // MARK: Ranking de grupos

    private(set) var rankingGrupos: [FilaRanking] = []

    func cargarRankingGrupos() async {
        guard let nube, let lista = try? await nube.traerRankingGrupos(), !lista.isEmpty || rankingGrupos.isEmpty else { return }
        rankingGrupos = lista
    }

    // MARK: Reacciones en los chats

    /// Pone mi reacción a un mensaje; si toco la misma que ya tenía, la saca.
    func reaccionar(_ mensaje: Mensaje, _ emoji: String, tipo: String, chatId: String) {
        guard puedeCambiar(), Mensaje.emojis.contains(emoji) else { return }
        let actual = mensaje.reacciones?[perfil.id] ?? ""
        nube?.enviar(.reaccion(tipo, chatId, mensaje.id, actual == emoji ? "" : emoji))
    }

    // MARK: Encuestas del grupo

    func seguirEncuestas(_ grupoId: String) { nube?.seguirEncuestas(grupoId) }
    func dejarEncuestas(_ grupoId: String) { nube?.dejarEncuestas(grupoId) }

    /// Las de la última semana, la más nueva primero.
    func encuestas(_ grupoId: String, ahora: Date = Date()) -> [Encuesta] {
        let desde = ahora.addingTimeInterval(-Encuesta.dias * 86400.0)
        return (encuestasPorGrupo[grupoId] ?? []).filter { $0.fecha > desde }.sorted { $0.fecha > $1.fecha }
    }

    /// Pedido de abrir "Crear" con la fecha y el grupo ya puestos (por ejemplo, desde una votación de horario).
    var borradorCrear: BorradorCrear? = nil

    /// Votación de día y hora en un grupo: cada opción es un horario.
    func crearVotacionHorario(_ horarios: [Date], en grupoId: String) -> Bool {
        guard puedeCambiar(), grupo(grupoId) != nil else { return false }
        let ordenados = horarios.sorted()
        guard Encuesta.horariosValidos(ordenados) else {
            aviso = "Elegí de 2 a 4 horarios distintos, todos más adelante que ahora."
            return false
        }
        var e = Encuesta(id: UUID().uuidString, grupoId: grupoId, autorId: perfil.id, autorNombre: perfil.nombre, pregunta: "¿Qué día jugamos?", opciones: ordenados.map { Encuesta.textoHorario($0) }, fecha: Date())
        e.horarios = ordenados
        encuestasPorGrupo[grupoId] = (encuestasPorGrupo[grupoId] ?? []) + [e]
        nube?.enviar(.encuesta(e))
        return true
    }

    /// Con el horario elegido, abre "Crear" con esa fecha y el grupo.
    func armarDesdeVotacion(_ encuesta: Encuesta, opcion: Int) {
        guard encuesta.esHorario, opcion >= 0, opcion < encuesta.horarios.count else { return }
        borradorCrear = BorradorCrear(fecha: encuesta.horarios[opcion], grupoId: encuesta.grupoId)
    }

    @discardableResult
    func crearEncuesta(_ pregunta: String, opciones: [String], en grupoId: String) -> Bool {
        guard puedeCambiar(), grupo(grupoId) != nil else { return false }
        let p = pregunta.trimmingCharacters(in: .whitespacesAndNewlines)
        let o = opciones.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        guard Encuesta.valida(pregunta: p, opciones: o) else {
            aviso = "Escribí la pregunta y de 2 a 4 opciones distintas."
            return false
        }
        if Moderacion.ofensivo(([p] + o).joined(separator: " ")) {
            aviso = Moderacion.aviso
            return false
        }
        let e = Encuesta(id: UUID().uuidString, grupoId: grupoId, autorId: perfil.id, autorNombre: perfil.nombre, pregunta: p, opciones: o, fecha: Date())
        encuestasPorGrupo[grupoId] = (encuestasPorGrupo[grupoId] ?? []) + [e]
        nube?.enviar(.encuesta(e))
        return true
    }

    func cerrarEncuesta(_ encuesta: Encuesta) {
        guard puedeCambiar(), encuesta.autorId == perfil.id, let nube else { return }
        var lista = encuestasPorGrupo[encuesta.grupoId] ?? []
        if let i = lista.firstIndex(where: { $0.id == encuesta.id }) {
            lista[i].cerrada = true
            encuestasPorGrupo[encuesta.grupoId] = lista
        }
        Task { @MainActor in await nube.cerrarEncuesta(encuesta.grupoId, encuesta.id) }
    }

    func votar(_ opcion: Int, en encuesta: Encuesta) {
        guard puedeCambiar(), opcion >= 0, opcion < encuesta.opciones.count, encuesta.abierta(), !encuesta.vencida(opcion) else { return }
        var lista = encuestasPorGrupo[encuesta.grupoId] ?? []
        if let i = lista.firstIndex(where: { $0.id == encuesta.id }) {
            lista[i].votos[perfil.id] = opcion
            encuestasPorGrupo[encuesta.grupoId] = lista
        }
        nube?.enviar(.votar(encuesta.grupoId, encuesta.id, opcion))
    }

    func enviarGrupo(_ texto: String, a grupoId: String) {
        guard puedeCambiar() else { return }
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        guard !limpio.isEmpty, grupo(grupoId) != nil else { return }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        let mensaje = Mensaje(id: UUID().uuidString, partidoId: "grupo:" + grupoId, autorId: perfil.id, autorNombre: perfil.nombre, texto: limpio, fecha: Date())
        mensajesPorGrupo[grupoId] = (mensajesPorGrupo[grupoId] ?? []) + [mensaje]
        nube?.enviar(.mensajeGrupo(grupoId, mensaje))
    }

    /// Partidos que vienen de un grupo.
    /// Partidos del grupo que ya se jugaron, del más nuevo al más viejo.
    func jugadosDe(_ grupoId: String) -> [Partido] {
        datos.partidos.filter { $0.grupoId == grupoId && !$0.cancelado && $0.fecha < Date() }.sorted { $0.fecha > $1.fecha }
    }

    /// Trae los resultados de los partidos jugados del grupo que todavía no tengo.
    func cargarResultadosDelGrupo(_ grupoId: String) async {
        await cargarResultados(jugadosDe(grupoId).prefix(30).map { $0.id })
    }

    /// Goleadores del grupo, con nombre.
    func goleadores(_ grupoId: String) -> [(nombre: String, goles: Int)] {
        let grupo = grupo(grupoId)
        let lista = jugadosDe(grupoId).compactMap { resultados[$0.id]?.resultado }
        return Goleadores.calcular(lista).map { fila in
            let nombre = grupo?.miembros[fila.id] ?? datos.jugadores.first(where: { $0.id == fila.id })?.nombre ?? "Ex integrante"
            return (nombre: nombre, goles: fila.goles)
        }
    }

    func partidosDe(_ grupoId: String) -> [Partido] {
        datos.partidos.filter { $0.grupoId == grupoId && !$0.cancelado && $0.fecha > Date() }.sorted { $0.fecha < $1.fecha }
    }

    // MARK: Chat con amigos

    func abrirChatAmigo(_ id: String) { nube?.seguirChatAmigo(id) }
    func cerrarChatAmigo(_ id: String) { nube?.dejarChatAmigo(id) }

    func mensajesAmigo(_ amigoId: String) -> [Mensaje] {
        (mensajesPorAmigo[amigoId] ?? []).sorted { $0.fecha < $1.fecha }
    }

    func nombreAmigo(_ id: String) -> String {
        if let nombre = perfil.amigos?[id] { return nombre }
        // Los del partido fijo o de un partido repetido pueden no ser amigos: el nombre sale de su perfil o de su pedido.
        if let jugador = jugador(id), !jugador.nombre.isEmpty { return jugador.nombre }
        if let pedido = datos.solicitudes.first(where: { $0.jugadorId == id }), !pedido.jugadorNombre.isEmpty { return pedido.jugadorNombre }
        return "Amigo"
    }

    /// Solo entre amigos, y nunca con alguien bloqueado.
    func enviarAmigo(_ texto: String, a amigoId: String) {
        guard puedeCambiar() else { return }
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        guard !limpio.isEmpty, esAmigo(amigoId), !bloqueado(amigoId) else { return }
        if Moderacion.ofensivo(limpio) {
            aviso = Moderacion.aviso
            return
        }
        let mensaje = Mensaje(id: UUID().uuidString, partidoId: "amigo:" + amigoId, autorId: perfil.id, autorNombre: perfil.nombre, texto: limpio, fecha: Date())
        mensajesPorAmigo[amigoId] = (mensajesPorAmigo[amigoId] ?? []) + [mensaje]
        nube?.enviar(.mensajeAmigo(amigoId, mensaje))
    }

    /// Lee el código de un enlace de invitación: https://.../amigo/K7P2QX o onefutbol://amigo/K7P2QX.
    static func codigoDeEnlace(_ enlace: String) -> String? {
        let partes = enlace.split(separator: "/").map { String($0) }
        guard let i = partes.lastIndex(of: "amigo"), i + 1 < partes.count else { return nil }
        let codigo = partes[i + 1].uppercased()
        guard codigo.count >= 4 && codigo.count <= 8 else { return nil }
        return codigo
    }

    /// Agrega al amigo del enlace, si hay uno pendiente.
    func usarCodigoPendiente() async {
        let codigo = codigoPendiente
        guard !codigo.isEmpty else { return }
        codigoPendiente = ""
        resultadoEnlace = await agregarPorCodigo(codigo, desdeEnlace: true)
    }

    // MARK: Ideas de los testers

    func abrirIdeas() { nube?.seguirIdeas() }
    func cerrarIdeas() { nube?.dejarIdeas() }

    /// Las más votadas primero; a igual votos, las más nuevas.
    var ideasVisibles: [Idea] {
        ideas.filter { !bloqueado($0.autorId) }.sorted { a, b in a.votos.count != b.votos.count ? a.votos.count > b.votos.count : a.fecha > b.fecha }
    }

    /// Devuelve false si no se publicó.
    @discardableResult func publicarIdea(_ tipo: TipoIdea, _ texto: String) -> Bool {
        guard puedeCambiar() else { return false }
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        guard !limpio.isEmpty, !Moderacion.ofensivo(limpio) else { return false }
        let idea = Idea(id: UUID().uuidString, autorId: perfil.id, autorNombre: perfil.nombre, tipo: tipo, texto: limpio, fecha: Date())
        ideas.append(idea)
        nube?.enviar(.idea(idea))
        return true
    }

    func borrarIdea(_ id: String) {
        guard puedeCambiar(), ideas.contains(where: { $0.id == id && $0.autorId == perfil.id }) else { return }
        ideas.removeAll(where: { $0.id == id })
        nube?.enviar(.bajaIdea(id))
    }

    func voteIdea(_ idea: Idea) -> Bool { idea.votos.contains(perfil.id) }

    /// Suma o saca mi voto.
    func votar(_ id: String) {
        guard puedeCambiar(), let indice = ideas.firstIndex(where: { $0.id == id }) else { return }
        let sumo = !ideas[indice].votos.contains(perfil.id)
        if sumo { ideas[indice].votos.append(perfil.id) } else { ideas[indice].votos.removeAll(where: { $0 == perfil.id }) }
        nube?.enviar(.voto(id, sumo))
    }

    private func cambiarTorneo(_ torneo: Torneo) {
        if let indice = torneos.firstIndex(where: { $0.id == torneo.id }) { torneos[indice] = torneo }
        guardar(.torneo(torneo))
    }

    // Guarda donde corresponda: en el teléfono o en Firebase.
    private func guardar(_ cambio: Cambio) {
        almacen?.guardar(datos)
        // Partidos privados o de grupo: se anota quién los puede ver (las reglas no dejan verlos a nadie más).
        switch cambio {
        case .partido(let p): nube?.enviar(.partido(conVisibles(p)))
        case .edicion(let p): nube?.enviar(.edicion(conVisibles(p)))
        default: nube?.enviar(cambio)
        }
    }

    /// Mis partidos privados o de grupo que vienen: si cambió quién los puede ver (sumé amigos,
    /// entró alguien al grupo, o son de antes de que existiera la lista), la actualiza.
    private func actualizarVisibles(_ partidos: [Partido]) {
        let ahora = Date()
        for p in partidos where p.organizadorId == perfil.id && !p.cancelado && p.fecha > ahora && (p.privado || !p.grupoId.isEmpty) {
            if !p.grupoId.isEmpty && grupo(p.grupoId) == nil { continue }
            let nuevo = conVisibles(p).visibles
            if nuevo != p.visibles.sorted() { nube?.enviar(.visibles(p.id, nuevo)) }
        }
    }

    /// Los que pueden ver este partido si no es abierto: los del grupo (e invitados), o mis amigos,
    /// más los que tienen lugar guardado o están invitados.
    func conVisibles(_ p: Partido) -> Partido {
        var nuevo = p
        guard p.privado || !p.grupoId.isEmpty else { nuevo.visibles = []; return nuevo }
        var ids = Set<String>()
        if !p.grupoId.isEmpty, let g = grupo(p.grupoId) {
            ids.formUnion(g.miembros.keys)
            ids.formUnion(g.invitados.keys)
        } else if p.privado {
            ids.formUnion((perfil.amigos ?? [:]).keys)
        }
        ids.formUnion(p.reservados.keys.filter { !$0.hasPrefix("ext:") })
        ids.formUnion(p.invitados.keys)
        ids.remove(p.organizadorId)
        nuevo.visibles = Array(ids.sorted().prefix(400))
        return nuevo
    }
}
