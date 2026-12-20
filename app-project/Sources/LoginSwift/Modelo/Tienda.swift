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

    // true si usa Firebase.
    var conCuenta: Bool { nube != nil }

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
        // Escucha las novedades. weak self evita que los objetos queden en memoria para siempre.
        nube.conectar { [weak self] novedad in self?.recibir(novedad) }
    }

    // nube? hace algo solo si hay una nube.
    func desconectar() {
        nube?.desconectar()
    }

    // Recibe cada novedad de Firebase y actualiza los datos.
    private func recibir(_ novedad: Novedad) {
        let yo = perfil.id
        switch novedad {
        // Reemplaza los partidos y escucha los chats que correspondan.
        case .partidos(let partidos):
            datos.partidos = partidos
            nube?.seguirChats(conChat.map { $0.id })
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
        }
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
        if sinConexion { aviso = "Necesitás internet para hacer esto. Mientras tanto podés ver tus partidos y chats." }
        return !sinConexion
    }

    // Atajo para no escribir datos.perfil.
    var perfil: Perfil { datos.perfil }

    // MARK: Consultas

    // first(where:) devuelve el primero que cumple, o nil.
    func partido(_ id: String) -> Partido? {
        datos.partidos.first(where: { $0.id == id })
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
        datos.solicitudes.filter { $0.partidoId == partidoId && $0.estado == estado }
    }

    // Cuántos lugares quedan en un puesto.
    func libres(_ partido: Partido, _ posicion: Posicion) -> Int {
        // reduce va sumando: total de lugares pedidos.
        let pedidos = partido.cupos.filter { $0.posicion == posicion }.reduce(0) { $0 + $1.cantidad }
        // Cuántos ya están ocupados.
        let ocupados = partido.aceptados.values.filter { $0 == posicion.rawValue }.count
        // max evita un número negativo.
        return max(0, pedidos - ocupados)
    }

    // Puestos donde todavía falta alguien.
    func posicionesLibres(_ partido: Partido) -> [Posicion] {
        partido.cupos.map { $0.posicion }.filter { libres(partido, $0) > 0 }
    }

    // Lugares libres en total.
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
        ordenar(datos.partidos.filter { esMio($0) && !$0.cancelado })
    }

    // Partidos a los que me sumé o pedí entrar.
    var unidos: [Partido] {
        ordenar(datos.partidos.filter { partido in
            guard let solicitud = miSolicitud(partido.id) else { return false }
            return solicitud.estado != .rechazada
        })
    }

    /// Partidos a los que me sumé y se cancelaron.
    var cancelados: [Partido] {
        unidos.filter { $0.cancelado }
    }

    /// Partidos con chat: los que creé y a los que ya me aceptaron.
    var conChat: [Partido] {
        ordenar(datos.partidos.filter { puedeChatear($0) })
    }

    // Puedo chatear si no se canceló y soy el organizador o me aceptaron.
    func puedeChatear(_ partido: Partido) -> Bool {
        !partido.cancelado && (esMio(partido) || partido.aceptados[perfil.id] != nil)
    }

    // Pedidos que tengo que responder.
    var pedidosPorResponder: [Solicitud] {
        let mios = creados.map { $0.id }
        return datos.solicitudes.filter { mios.contains($0.partidoId) && $0.estado == .pendiente }
    }

    // Respuestas que me dieron a mí.
    var respuestas: [Solicitud] {
        datos.solicitudes.filter { $0.jugadorId == perfil.id && $0.estado != .pendiente && partido($0.partidoId)?.cancelado == false }
    }

    // Mensajes de un partido, del más viejo al más nuevo.
    func mensajes(_ partidoId: String) -> [Mensaje] {
        datos.mensajes.filter { $0.partidoId == partidoId }.sorted { $0.fecha < $1.fecha }
    }

    // Kilómetros hasta un partido.
    func distancia(_ partido: Partido) -> Double {
        centro.distancia(a: partido.lugar)
    }

    /// Punto desde el que se mira el mapa.
    var centro: Coordenada { filtros.lugar?.punto ?? perfil.punto }

    /// Todo lo que se marca en el mapa, del más cercano al más lejano: los partidos disponibles y los míos.
    func enMapa(ahora: Date = Date()) -> [Partido] {
        // Los partidos en los que participo, futuros y sin cancelar.
        let mios = datos.partidos.filter { partido in
            !partido.cancelado && partido.fecha > ahora && participo(partido) && pasaFiltros(partido, ahora: ahora)
        }
        // Suma los disponibles y ordena por cercanía.
        return (mios + disponibles(ahora: ahora)).sorted { distancia($0) < distancia($1) }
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
                && !partido.cancelado
                // No pedí lugar todavía.
                && miSolicitud(partido.id) == nil
                // No pasó.
                && partido.fecha > ahora
                // Queda lugar.
                && lugaresLibres(partido) > 0
                && pasaFiltros(partido, ahora: ahora)
        })
    }

    // Aplica los filtros elegidos.
    private func pasaFiltros(_ partido: Partido, ahora: Date) -> Bool {
        if let formato = filtros.formato, partido.formato != formato { return false }
        // Los filtros de puesto no se aplican a mis partidos: siempre los veo.
        if !participo(partido) {
            if let posicion = filtros.posicion, libres(partido, posicion) == 0 { return false }
            if filtros.paraMi && !faltaMiPuesto(partido) { return false }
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

    // Cambia el formato del filtro. Si el puesto elegido no existe en ese formato, lo saca.
    func filtrarFormato(_ formato: Formato?) {
        filtros.formato = formato
        if let formato, let posicion = filtros.posicion, !formato.posiciones.contains(posicion) { filtros.posicion = nil }
    }

    func guardarPerfil(_ nuevo: Perfil) {
        // Si cambió de zona, el mapa vuelve a la nueva.
        if nuevo.punto != perfil.punto { filtros.lugar = nil }
        // Cambia los datos primero, para que se vea al instante...
        datos.perfil = nuevo
        // ...y después los guarda.
        guardar(.perfil(nuevo))
    }

    // Elige o saca un puesto.
    func tocarPuesto(_ formato: Formato, _ posicion: Posicion) {
        datos.perfil.puestos = Puestos.tocar(perfil.puestos, formato, posicion)
        guardar(.perfil(datos.perfil))
    }

    // Crea un partido y lo publica.
    func crear(formato: Formato, direccion: String, zona: String, lugar: Coordenada, fecha: Date, cupos: [Cupo]) {
        guard puedeCambiar() else { return }
        let partido = Partido(
            // UUID genera un código único.
            id: UUID().uuidString, formato: formato, direccion: direccion, zona: zona, lugar: lugar,
            fecha: fecha, organizadorId: perfil.id, organizadorNombre: perfil.nombre,
            // Guarda solo los puestos donde se busca alguien.
            cupos: cupos.filter { $0.cantidad > 0 }
        )
        datos.partidos.append(partido)
        guardar(.partido(partido))
    }

    // Cancela un partido, solo si es mío.
    func cancelar(_ partidoId: String) {
        guard puedeCambiar() else { return }
        guard let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        // No se borra: quienes se sumaron tienen que ver que se canceló.
        datos.partidos[indice].cancelado = true
        guardar(.cancelacion(partidoId))
    }

    // Pide un lugar. El guard controla que se pueda.
    func pedirLugar(_ partidoId: String, posicion: Posicion) {
        guard puedeCambiar() else { return }
        guard let partido = partido(partidoId), !esMio(partido), miSolicitud(partidoId) == nil, libres(partido, posicion) > 0 else { return }
        // El id junta partido y jugador: así nadie puede pedir dos veces.
        let solicitud = Solicitud(id: "\(partidoId)_\(perfil.id)", partidoId: partidoId, organizadorId: partido.organizadorId, jugadorId: perfil.id, jugadorNombre: perfil.nombre, posicion: posicion, estado: .pendiente)
        datos.solicitudes.append(solicitud)
        guardar(.pedido(solicitud))
    }

    // Retira el pedido o se baja del partido.
    func bajarme(_ partidoId: String) {
        guard puedeCambiar() else { return }
        guard let solicitud = miSolicitud(partidoId), solicitud.estado != .rechazada else { return }
        // Borra mi pedido.
        datos.solicitudes.removeAll(where: { $0.id == solicitud.id })
        // Libera el lugar.
        if let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }) {
            datos.partidos[indice].aceptados[perfil.id] = nil
        }
        guardar(.baja(solicitud))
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
    func enviar(_ texto: String, a partidoId: String) {
        guard puedeCambiar() else { return }
        // Saca espacios y limita a 500 letras.
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        // No manda mensajes vacíos ni a chats ajenos.
        guard !limpio.isEmpty, let partido = partido(partidoId), puedeChatear(partido) else { return }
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

    // Guarda donde corresponda: en el teléfono o en Firebase.
    private func guardar(_ cambio: Cambio) {
        almacen?.guardar(datos)
        nube?.enviar(cambio)
    }
}
