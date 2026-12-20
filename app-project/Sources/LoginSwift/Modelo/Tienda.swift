import Foundation
import Observation

/// Estado y reglas de la app. Las pantallas solo hablan con esta clase.
@MainActor @Observable final class Tienda {
    private(set) var datos: Datos
    var filtros: Filtros
    /// Último problema para mostrar, o vacío.
    var aviso: String = ""

    private let almacen: Almacen?
    private let nube: Nube?
    private var jugadoresPedidos: Set<String> = []

    var conCuenta: Bool { nube != nil }

    /// Modo de prueba, con los datos en el teléfono.
    init(almacen: Almacen) {
        self.almacen = almacen
        self.nube = nil
        let iniciales = almacen.cargar() ?? DatosDePrueba.crear()
        self.datos = iniciales
        self.filtros = Filtros()
    }

    /// Con cuenta: los datos llegan de Firebase y se actualizan solos.
    init(nube: Nube, perfil: Perfil) {
        self.almacen = nil
        self.nube = nube
        self.datos = Datos(perfil: perfil, partidos: [], solicitudes: [], mensajes: [], jugadores: [])
        self.filtros = Filtros()
        nube.conectar { [weak self] novedad in self?.recibir(novedad) }
    }

    func desconectar() {
        nube?.desconectar()
    }

    private func recibir(_ novedad: Novedad) {
        let yo = perfil.id
        switch novedad {
        case .partidos(let partidos):
            datos.partidos = partidos
            nube?.seguirChats(conChat.map { $0.id })
        case .misPedidos(let pedidos):
            datos.solicitudes = datos.solicitudes.filter { $0.jugadorId != yo } + pedidos
        case .pedidosRecibidos(let pedidos):
            datos.solicitudes = datos.solicitudes.filter { $0.jugadorId == yo } + pedidos
            for pedido in pedidos where !jugadoresPedidos.contains(pedido.jugadorId) {
                jugadoresPedidos.insert(pedido.jugadorId)
                nube?.traerJugador(pedido.jugadorId)
            }
        case .mensajes(let partidoId, let mensajes):
            datos.mensajes = datos.mensajes.filter { $0.partidoId != partidoId } + mensajes
        case .jugador(let jugador):
            datos.jugadores = datos.jugadores.filter { $0.id != jugador.id } + [jugador]
        case .problema(let texto):
            aviso = texto
        }
    }

    var perfil: Perfil { datos.perfil }

    // MARK: Consultas

    func partido(_ id: String) -> Partido? {
        datos.partidos.first(where: { $0.id == id })
    }

    func solicitud(_ id: String) -> Solicitud? {
        datos.solicitudes.first(where: { $0.id == id })
    }

    func jugador(_ id: String) -> Jugador? {
        datos.jugadores.first(where: { $0.id == id })
    }

    func esMio(_ partido: Partido) -> Bool {
        partido.organizadorId == perfil.id
    }

    func miSolicitud(_ partidoId: String) -> Solicitud? {
        datos.solicitudes.first(where: { $0.partidoId == partidoId && $0.jugadorId == perfil.id })
    }

    func solicitudes(_ partidoId: String, estado: EstadoSolicitud) -> [Solicitud] {
        datos.solicitudes.filter { $0.partidoId == partidoId && $0.estado == estado }
    }

    func libres(_ partido: Partido, _ posicion: Posicion) -> Int {
        let pedidos = partido.cupos.filter { $0.posicion == posicion }.reduce(0) { $0 + $1.cantidad }
        let ocupados = partido.aceptados.values.filter { $0 == posicion.rawValue }.count
        return max(0, pedidos - ocupados)
    }

    func posicionesLibres(_ partido: Partido) -> [Posicion] {
        partido.cupos.map { $0.posicion }.filter { libres(partido, $0) > 0 }
    }

    func lugaresLibres(_ partido: Partido) -> Int {
        partido.cupos.reduce(0) { $0 + libres(partido, $1.posicion) }
    }

    func titulo(_ partido: Partido) -> String {
        let posiciones = posicionesLibres(partido)
        guard let primera = posiciones.first else { return "Equipo completo" }
        if posiciones.count == 1 && libres(partido, primera) == 1 {
            return "Falta \(primera.nombre.lowercased())"
        }
        return "Faltan \(lugaresLibres(partido)) jugadores"
    }

    var creados: [Partido] {
        ordenar(datos.partidos.filter { esMio($0) && !$0.cancelado })
    }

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

    func puedeChatear(_ partido: Partido) -> Bool {
        !partido.cancelado && (esMio(partido) || partido.aceptados[perfil.id] != nil)
    }

    var pedidosPorResponder: [Solicitud] {
        let mios = creados.map { $0.id }
        return datos.solicitudes.filter { mios.contains($0.partidoId) && $0.estado == .pendiente }
    }

    var respuestas: [Solicitud] {
        datos.solicitudes.filter { $0.jugadorId == perfil.id && $0.estado != .pendiente && partido($0.partidoId)?.cancelado == false }
    }

    func mensajes(_ partidoId: String) -> [Mensaje] {
        datos.mensajes.filter { $0.partidoId == partidoId }.sorted { $0.fecha < $1.fecha }
    }

    func distancia(_ partido: Partido) -> Double {
        centro.distancia(a: partido.lugar)
    }

    /// Punto desde el que se mira el mapa.
    var centro: Coordenada { filtros.lugar?.punto ?? perfil.punto }

    /// Todo lo que se marca en el mapa, del más cercano al más lejano: los partidos disponibles y los míos.
    func enMapa(ahora: Date = Date()) -> [Partido] {
        let mios = datos.partidos.filter { partido in
            !partido.cancelado && partido.fecha > ahora && participo(partido) && pasaFiltros(partido, ahora: ahora)
        }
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
            !esMio(partido)
                && !partido.cancelado
                && miSolicitud(partido.id) == nil
                && partido.fecha > ahora
                && lugaresLibres(partido) > 0
                && pasaFiltros(partido, ahora: ahora)
        })
    }

    private func pasaFiltros(_ partido: Partido, ahora: Date) -> Bool {
        if let formato = filtros.formato, partido.formato != formato { return false }
        if !participo(partido) {
            if let linea = filtros.linea, !posicionesLibres(partido).contains(where: { $0.linea == linea }) { return false }
            if filtros.paraMi && !faltaMiPuesto(partido) { return false }
        }
        return pasaDia(partido.fecha, ahora: ahora) && pasaFranja(partido.fecha)
    }

    private func pasaDia(_ fecha: Date, ahora: Date) -> Bool {
        let calendario = Calendar.current
        let hoy = calendario.startOfDay(for: ahora)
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

    private func pasaFranja(_ fecha: Date) -> Bool {
        let hora = Calendar.current.component(.hour, from: fecha)
        switch filtros.franja {
        case .cualquiera: return true
        case .manana: return hora < 13
        case .tarde: return hora >= 13 && hora < 19
        case .noche: return hora >= 19
        }
    }

    private func ordenar(_ partidos: [Partido]) -> [Partido] {
        partidos.sorted { $0.fecha < $1.fecha }
    }

    // MARK: Acciones

    func guardarPerfil(_ nuevo: Perfil) {
        if nuevo.punto != perfil.punto { filtros.lugar = nil }
        datos.perfil = nuevo
        guardar(.perfil(nuevo))
    }

    func tocarPuesto(_ formato: Formato, _ posicion: Posicion) {
        datos.perfil.puestos = Puestos.tocar(perfil.puestos, formato, posicion)
        guardar(.perfil(datos.perfil))
    }

    func crear(formato: Formato, direccion: String, zona: String, lugar: Coordenada, fecha: Date, cupos: [Cupo]) {
        let partido = Partido(
            id: UUID().uuidString, formato: formato, direccion: direccion, zona: zona, lugar: lugar,
            fecha: fecha, organizadorId: perfil.id, organizadorNombre: perfil.nombre,
            cupos: cupos.filter { $0.cantidad > 0 }
        )
        datos.partidos.append(partido)
        guardar(.partido(partido))
    }

    func cancelar(_ partidoId: String) {
        guard let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }), esMio(datos.partidos[indice]) else { return }
        // No se borra: quienes se sumaron tienen que ver que se canceló.
        datos.partidos[indice].cancelado = true
        guardar(.cancelacion(partidoId))
    }

    func pedirLugar(_ partidoId: String, posicion: Posicion) {
        guard let partido = partido(partidoId), !esMio(partido), miSolicitud(partidoId) == nil, libres(partido, posicion) > 0 else { return }
        let solicitud = Solicitud(id: "\(partidoId)_\(perfil.id)", partidoId: partidoId, organizadorId: partido.organizadorId, jugadorId: perfil.id, jugadorNombre: perfil.nombre, posicion: posicion, estado: .pendiente)
        datos.solicitudes.append(solicitud)
        guardar(.pedido(solicitud))
    }

    func bajarme(_ partidoId: String) {
        guard let solicitud = miSolicitud(partidoId), solicitud.estado != .rechazada else { return }
        datos.solicitudes.removeAll(where: { $0.id == solicitud.id })
        if let indice = datos.partidos.firstIndex(where: { $0.id == partidoId }) {
            datos.partidos[indice].aceptados[perfil.id] = nil
        }
        guardar(.baja(solicitud))
    }

    /// Acepta o rechaza un pedido. Devuelve false si ya no quedan lugares en esa posición.
    @discardableResult func responder(_ solicitudId: String, aceptar: Bool) -> Bool {
        guard let indice = datos.solicitudes.firstIndex(where: { $0.id == solicitudId }) else { return false }
        let solicitud = datos.solicitudes[indice]
        guard solicitud.estado == .pendiente, let partido = partido(solicitud.partidoId), esMio(partido) else { return false }
        if aceptar && libres(partido, solicitud.posicion) == 0 { return false }
        datos.solicitudes[indice].estado = aceptar ? .aceptada : .rechazada
        if aceptar, let lugar = datos.partidos.firstIndex(where: { $0.id == partido.id }) {
            datos.partidos[lugar].aceptados[solicitud.jugadorId] = solicitud.posicion.rawValue
        }
        guardar(.respuesta(datos.solicitudes[indice]))
        return true
    }

    func enviar(_ texto: String, a partidoId: String) {
        let limpio = String(texto.trimmingCharacters(in: .whitespacesAndNewlines).prefix(500))
        guard !limpio.isEmpty, let partido = partido(partidoId), puedeChatear(partido) else { return }
        let mensaje = Mensaje(id: UUID().uuidString, partidoId: partidoId, autorId: perfil.id, autorNombre: perfil.nombre, texto: limpio, fecha: Date())
        datos.mensajes.append(mensaje)
        guardar(.mensaje(mensaje))
    }

    func restaurarDatosDePrueba() {
        let miPerfil = perfil
        datos = DatosDePrueba.crear()
        datos.perfil = miPerfil
        almacen?.guardar(datos)
    }

    private func guardar(_ cambio: Cambio) {
        almacen?.guardar(datos)
        nube?.enviar(cambio)
    }
}
