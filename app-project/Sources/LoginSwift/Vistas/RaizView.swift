import SwiftUI

// Las cinco pestañas, en el orden en que aparecen.
enum Pestana: Int, CaseIterable, Identifiable, Hashable {
    case perfil, mapa, crear, competir, avisos

    var id: Int { rawValue }

    // Texto de cada pestaña.
    var nombre: String {
        switch self {
        case .perfil: return "Perfil"
        case .mapa: return "Mapa"
        case .crear: return "Crear"
        case .competir: return "Torneos"
        case .avisos: return "Avisos"
        }
    }

    // Dibujo de cada pestaña. Son símbolos que ya trae el sistema, salvo el trofeo, que es propio.
    var icono: String {
        switch self {
        case .perfil: return "person.fill"
        case .mapa: return "mappin.circle.fill"
        case .crear: return "plus.circle.fill"
        case .competir: return Icono.trofeo
        case .avisos: return "bell.fill"
        }
    }
}

// Pantallas que se abren encima de las pestañas. Algunas llevan el id de lo que muestran.
enum Ruta: Hashable {
    case detalle(String)
    case chat(String)
    /// Perfil de quien mandó la solicitud con ese id.
    case solicitante(String)
    case ajustes
    case torneo(String)
    case chatTorneo(String)
    case amigos
    case chatAmigo(String)
    case grupos
    case grupo(String)
    case rankingGrupos
    case chatGrupo(String)
    /// Perfil público de otro jugador (id y nombre, que se muestra mientras carga el resto).
    case jugador(String, String)
}

// Pantalla principal, con las pestañas.
struct RaizView: View {
    // @Bindable permite cambiar los datos de la Tienda desde acá.
    @Bindable var tienda: Tienda
    @Environment(Sesion.self) var sesion
    // Pestaña abierta.
    @State private var pestana: Pestana = .perfil
    // Pantallas abiertas una encima de otra. Vacío: se ven las pestañas.
    @State private var camino: [Ruta] = []
    // Android: pestañas que ya se abrieron (se mantienen armadas para volver al toque).
    @State private var visitadas: Set<Pestana> = [Pestana.perfil]
    @Environment(\.openURL) var openURL

    var body: some View {
        // NavigationStack maneja el avanzar y el volver.
        NavigationStack(path: $camino) {
            VStack(spacing: 0) {
                if tienda.esVisitante { franjaVisitante }
                #if SKIP
                // La beta vieja (APK): ahora One se baja de Google Play.
                if hayBuscadorDeVersion() { franjaPasarseAPlay }
                #endif
                paginas
                if tienda.sinConexion { franjaSinConexion }
                barra
            }
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .sinBarraDeNavegacion()
            // Qué pantalla corresponde a cada ruta.
            .navigationDestination(for: Ruta.self) { ruta in
                switch ruta {
                case .detalle(let id): DetalleView(partidoId: id, abrir: abrir)
                case .chat(let id): ChatView(partidoId: id)
                case .solicitante(let id): SolicitanteView(solicitudId: id)
                case .ajustes: AjustesView()
                case .torneo(let id): TorneoView(torneoId: id, abrir: abrir)
                case .chatTorneo(let id): ChatView(partidoId: id, esTorneo: true)
                case .amigos: AmigosView()
                case .chatAmigo(let id): ChatView(partidoId: id, esTorneo: false, esAmigo: true)
                case .grupos: GruposView(abrir: abrir)
                case .rankingGrupos: RankingGruposView()
                case .grupo(let id): GrupoView(grupoId: id, abrir: abrir)
                case .chatGrupo(let id): ChatView(partidoId: id, esTorneo: false, esAmigo: false, esGrupo: true)
                case .jugador(let id, let nombre): JugadorView(jugadorId: id, nombreConocido: nombre)
                }
            }
        }
        // Comparte la Tienda con todas las pantallas de adentro.
        .environment(tienda)
        // La primera vez, tres pasos para entender la app.
        .sheet(isPresented: Binding(get: { tienda.mostrarBienvenida && !tienda.esVisitante }, set: { if !$0 { tienda.cerrarBienvenida() } })) {
            BienvenidaView { tienda.cerrarBienvenida() }
        }
        // Después de actualizar, una vez: qué hay de nuevo.
        .sheet(isPresented: Binding(get: { !tienda.esVisitante && !tienda.mostrarBienvenida && !tienda.novedades.isEmpty }, set: { if !$0 { tienda.cerrarNovedades() } })) {
            NovedadesView(novedades: tienda.novedades, verGuia: {
                tienda.cerrarNovedades()
                tienda.mostrarBienvenida = true
            }) { tienda.cerrarNovedades() }
        }
        // Sin cuenta se arranca en el mapa.
        .onAppear { if tienda.esVisitante { pestana = .mapa } }
        // Desde una votación de horario: va a "Crear" con la fecha y el grupo puestos.
        .onChange(of: tienda.borradorCrear) { _, nuevo in
            if nuevo != nil {
                camino = []
                pestana = .crear
            }
        }
        #if DEBUG && !SKIP
        // Recorrido automático para grabar publicidades (argumento -demoGuion).
        .task { await guionDemo() }
        #endif
        #if SKIP
        // Widget de Android: cada vez que cambia mi próximo partido, se actualiza.
        .task(id: tienda.claveWidget) {
            let r = tienda.resumenWidget
            guardarWidgetAndroid(modo: r?.modo ?? "", id: r?.id ?? "", fecha: r?.fecha.timeIntervalSince1970 ?? 0.0, cancha: r?.cancha ?? "", libres: r?.libres ?? 0, total: r?.total ?? 0, falta: r?.falta ?? "", clima: r?.clima ?? "", esMio: r?.esMio ?? false, cabecera: r?.cabecera ?? "", grande: r?.grande ?? "", detalle: r?.detalle ?? "", opciones: (r?.opciones ?? []).joined(separator: "\n"), votos: (r?.votos ?? []).map { "\($0)" }.joined(separator: ","))
        }
        #endif
        // Llegó un enlace de invitación: agrega a ese amigo.
        .task(id: tienda.codigoPendiente) { await tienda.usarCodigoPendiente() }
        // El widget pidió abrir un grupo (votación abierta).
        .task(id: tienda.grupoAbrir) {
            let id = tienda.grupoAbrir
            guard !id.isEmpty else { return }
            tienda.grupoAbrir = ""
            camino.append(Ruta.grupo(id))
        }
        // Llegó el link de un grupo: entra y lo abre.
        .task(id: tienda.grupoPendiente) {
            if let id = await tienda.usarGrupoPendiente() {
                try? await Task.sleep(nanoseconds: 800_000_000)
                camino.append(Ruta.grupo(id))
            }
        }
        // Llegó el enlace de un partido: lo abre.
        .task(id: tienda.partidoPendiente) {
            if let id = await tienda.usarPartidoPendiente() { camino.append(Ruta.detalle(id)) }
        }
        // Se pidió ver el perfil de un jugador (desde el menú de cualquier pantalla).
        .onChange(of: tienda.jugadorPedido) { _, persona in
            guard let persona else { return }
            camino.append(Ruta.jugador(persona.id, persona.nombre))
            tienda.jugadorPedido = nil
        }
        .alert("Amigos", isPresented: Binding(get: { !tienda.resultadoEnlace.isEmpty }, set: { if !$0 { tienda.resultadoEnlace = "" } })) {
            Button("OK") { tienda.resultadoEnlace = "" }
        } message: {
            Text(tienda.resultadoEnlace)
        }
        // Cartel de error: se ve cuando aviso tiene texto, y al cerrarlo lo vacía.
        .alert(tienda.sinConexion ? "Sin conexión" : "Algo falló", isPresented: Binding(get: { !tienda.aviso.isEmpty }, set: { if !$0 { tienda.aviso = "" } })) {
            Button("Entendido") { tienda.aviso = "" }
        } message: {
            Text(tienda.aviso)
        }
    }

    #if DEBUG && !SKIP
    /// Pasea por las pantallas solo, con pausas, para grabar el simulador sin tocar nada.
    private func guionDemo() async {
        let argumentos = ProcessInfo.processInfo.arguments
        guard argumentos.contains("-demo") else { return }
        tienda.mostrarBienvenida = false
        tienda.novedades = []
        func esperar(_ segundos: Double) async { try? await Task.sleep(nanoseconds: UInt64(segundos * 1_000_000_000)) }
        if argumentos.contains("-demoRevancha") {
            tienda.cargarRevanchaDemo()
            await esperar(2.5)
            // 1. Tu grupo fijo.
            camino.append(Ruta.grupo("g-pibes")); await esperar(5)
            camino = []; await esperar(0.8)
            // 2. El vs de ayer: perdimos 2 a 3, y el botón de la revancha.
            camino.append(Ruta.detalle("rv1")); await esperar(7)
            // 3. La revancha armada, con lugar guardado y para desafiar.
            if let nuevo = tienda.repetir("rv1") {
                camino = []; await esperar(0.8)
                camino.append(Ruta.detalle(nuevo)); await esperar(6)
            }
            // 4. El ranking de grupos.
            camino = []; await esperar(0.8)
            camino.append(Ruta.rankingGrupos); await esperar(6)
            return
        }
        if argumentos.contains("-demoNovedades") {
            tienda.cargarNovedadesDemo()
            await esperar(2.5)
            // 1. Feed de amigos (Avisos → Amigos).
            pestana = .avisos; await esperar(1.5)
            tienda.solapaAvisosDemo = 2; await esperar(10)
            // 2. Votación de día y hora en el chat del grupo.
            camino.append(Ruta.chatGrupo("g-pibes")); await esperar(9)
            camino = []; await esperar(0.8)
            // 3. Fotos del partido de ayer.
            camino.append(Ruta.detalle("rv1")); await esperar(10)
            camino = []; await esperar(0.8)
            // 4. Buscar jugadores cerca para el partido que falta completar.
            camino.append(Ruta.detalle("p7")); await esperar(12)
            return
        }
        if argumentos.contains("-demoIndeciso") {
            tienda.cargarNovedadesDemo()
            tienda.demoIndeciso(paso: "inicio")
            await esperar(2.5)
            // 1. El grupo: el link para invitar y la votación abajo.
            camino.append(Ruta.grupo("g-pibes")); await esperar(4)
            // 2. El chat del grupo: la votación queda fija arriba. Tocás la barra y se abre.
            camino.append(Ruta.chatGrupo("g-pibes")); await esperar(3)
            tienda.demoVerEncuesta = true; await esperar(1.5)
            // Los votos van entrando con la ventana abierta; yo voto jueves.
            for (quien, opcion) in [("bruno", 0), ("nico", 1), ("yo", 0), ("sofi", 0)] {
                tienda.demoIndeciso(paso: "voto", quien: quien, opcion: opcion)
                await esperar(1.2)
            }
            tienda.demoVerEncuesta = false; await esperar(1)
            // De vuelta en el chat, lo comentan.
            for (quien, texto) in [("bruno", "Voté jueves, ahí sí puedo"), ("nico", "Yo viernes"), ("sofi", "Jueves 🙌")] {
                tienda.demoIndeciso(paso: "mensaje", quien: quien, texto: texto)
                await esperar(0.9)
            }
            tienda.demoIndeciso(paso: "voto", quien: "lucia", opcion: 0)
            tienda.demoIndeciso(paso: "mensaje", quien: "lucia", texto: "Jueves entonces")
            await esperar(1.5)
            // 3. Se cierra: gana el jueves. Vuelve al grupo para ver "Armar el partido".
            tienda.demoIndeciso(paso: "cerrar")
            await esperar(3)
            camino.removeLast(); await esperar(5)
            return
        }
        if argumentos.contains("-demoVenis") {
            tienda.cargarNovedadesDemo()
            tienda.demoVenis(paso: "inicio")
            await esperar(2.5)
            // El partido de mañana: "¿Venís?" arriba, nadie confirmó.
            camino.append(Ruta.detalle("venis")); await esperar(3)
            tienda.demoVenis(paso: "voto", quien: "yo"); await esperar(1.2)
            for quien in ["sofi", "nico", "t1", "lucia", "martin", "t2", "t3", "t4", "bruno"] {
                tienda.demoVenis(paso: "voto", quien: quien); await esperar(0.7)
            }
            await esperar(4)
            return
        }
        if argumentos.contains("-demoFalta1") {
            await esperar(2.5)
            // 1. Armás el partido: la pantalla Crear se completa sola y lo publica (CrearView).
            pestana = .crear; await esperar(17.5)
            let id = tienda.ultimoCreado?.id ?? "f1"
            if tienda.ultimoCreado == nil { tienda.cargarFalta1Demo() }
            // 2. Tu partido: falta 1 (arquero). Baja solo hasta "Pedir refuerzo" y "Avisar a la zona".
            camino.append(Ruta.detalle(id)); await esperar(4.5)
            // Avisa a los de la zona.
            tienda.avisarUrgente(id); await esperar(2.5)
            // 3. Opcional: ofrecés un refuerzo.
            tienda.ofrecerPago(id, monto: 3000); await esperar(4)
            // 4. Te llega el pedido de un arquero.
            tienda.demoPedidoFalta1(id)
            camino = []; pestana = .avisos; await esperar(4)
            camino.append(Ruta.solicitante("f1_tomi")); await esperar(4)
            // 5. Lo aceptás: equipo completo.
            tienda.responder("f1_tomi", aceptar: true)
            camino = []; await esperar(0.8)
            camino.append(Ruta.detalle(id)); await esperar(5)
            return
        }
        if argumentos.contains("-demoTorneo") {
            tienda.cargarTorneosDemo()
            await esperar(3)
            pestana = .competir; await esperar(3.5)
            camino.append(Ruta.torneo("demo-abierto")); await esperar(4.5)
            tienda.demoInvitar(); await esperar(3)
            if let invitacion = tienda.invitacionesParaMi("demo-abierto").first { tienda.responderInvitacion(invitacion, aceptar: true) }
            await esperar(3.5)
            camino = []; await esperar(1.5)
            camino.append(Ruta.torneo("demo-semis")); await esperar(5)
            camino = []; await esperar(1.5)
            camino.append(Ruta.torneo("demo-final")); await esperar(6)
            return
        }
        guard argumentos.contains("-demoGuion") else { return }
                await esperar(4)
        pestana = .mapa; await esperar(4)
        pestana = .crear; await esperar(4)
        pestana = .mapa; await esperar(1)
        camino.append(Ruta.detalle("p8")); await esperar(5)
        camino = []; await esperar(1)
        camino.append(Ruta.detalle("p9")); await esperar(5)
        camino = []
        pestana = .avisos; await esperar(4)
        pestana = .perfil
    }
    #endif

    // Abre una pantalla: la agrega al final de la pila.
    private func abrir(_ ruta: Ruta) {
        camino.append(ruta)
    }

    // Las cinco páginas.
    private var paginas: some View {
        #if SKIP
        // Android: las páginas en fila hacían que, al tocar una pestaña lejana, pasara deslizando por todas
        // las del medio (mapa incluido) y se veía trabado. Acá cambia directo, con un fundido corto.
        // Cada página se arma la primera vez que se abre y queda guardada, así no pierde lo que tenía.
        // Antes quedaban armadas las 5 pestañas, una encima de otra: cada cambio de datos redibujaba las 5 y
        // Android se trababa. Ahora solo queda armado el mapa (es lo que más tarda en cargar); las demás se arman al abrirlas.
        return ZStack {
            if visitadas.contains(Pestana.mapa) || pestana == Pestana.mapa {
                pagina(Pestana.mapa)
                    .opacity(pestana == Pestana.mapa ? 1.0 : 0.0)
                    .allowsHitTesting(pestana == Pestana.mapa)
            }
            if pestana != Pestana.mapa {
                pagina(pestana)
                    .id(pestana)
                    .transition(.opacity)
            }
        }
        .onChange(of: pestana) { _, nueva in
            visitadas.insert(nueva)
            cerrarTeclado()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        #else
        return TabView(selection: $pestana) {
            // tag une cada página con su pestaña.
            ForEach(Pestana.allCases) { opcion in
                pagina(opcion).tag(opcion)
            }
        }
        .deslizable()
        // Al cambiar de pestaña, baja el teclado.
        .onChange(of: pestana) { cerrarTeclado() }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        #endif
    }

    // Qué hay en cada pestaña. Sin cuenta solo anda el mapa: las demás invitan a crearla.
    @ViewBuilder
    private func pagina(_ opcion: Pestana) -> some View {
        switch opcion {
        case .perfil:
            if tienda.esVisitante { SinCuentaView(pestana: Pestana.perfil) } else { PerfilView(abrir: abrir) }
        case .mapa:
            BuscarView(abrir: abrir)
        case .crear:
            if tienda.esVisitante { SinCuentaView(pestana: Pestana.crear) } else { CrearView(abrir: abrir) }
        case .competir:
            if tienda.esVisitante { SinCuentaView(pestana: Pestana.competir) } else { CompetirView(abrir: abrir) }
        case .avisos:
            if tienda.esVisitante { SinCuentaView(pestana: Pestana.avisos) } else { AvisosView(abrir: abrir) }
        }
    }

    // Arriba de todo mientras se mira sin cuenta.
    private var franjaVisitante: some View {
        HStack(spacing: 10) {
            Text("Estás mirando sin cuenta").font(.footnote).fontWeight(.semibold).foregroundStyle(Color.white)
            Spacer()
            Button {
                sesion.crearCuentaDesdeVisitante(partido: nil)
            } label: {
                Text("Crear cuenta").font(.footnote).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 12).frame(height: 32).background(Tema.lima).clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Tema.panel)
    }

    // Se ve mientras no hay internet.
    private var franjaPasarseAPlay: some View {
        Button {
            if let url = URL(string: "https://uchalabs.pages.dev/probar") { openURL(url) }
        } label: {
            Text("One ya está en Google Play. Tocá acá, desinstalá esta versión y bajala de Play: tu cuenta y tus partidos quedan.")
                .font(.footnote)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .foregroundStyle(Tema.barra)
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(Tema.lima)
        }
        .buttonStyle(.plain)
    }

    private var franjaSinConexion: some View {
        Text("Sin conexión. Ves lo último que se cargó.")
            .font(.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(Tema.barra)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Tema.aviso)
    }

    // Barra de abajo.
    private var barra: some View {
        HStack(spacing: 0) {
            // Un botón por pestaña.
            ForEach(Pestana.allCases) { opcion in
                Button {
                    #if SKIP
                    // En Android cambia directo: la página hace su propio fundido corto (ver paginas).
                    pestana = opcion
                    #else
                    // withAnimation hace el cambio deslizando.
                    withAnimation { pestana = opcion }
                    #endif
                } label: {
                    VStack(spacing: 3) {
                        // El número rojo: pedidos por responder y mensajes sin leer.
                        ZStack(alignment: .topTrailing) {
                            Icono(nombre: opcion.icono, tamano: 20.0, color: pestana == opcion ? Tema.lima : Tema.tenue).frame(width: 34, height: 26)
                            if opcion == .avisos && tienda.avisosPendientes > 0 {
                                Text(tienda.avisosPendientes > 99 ? "99+" : "\(tienda.avisosPendientes)")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundStyle(Color.white)
                                    .padding(.horizontal, 5)
                                    .frame(minWidth: 18, minHeight: 18)
                                    .background(Color.red)
                                    .clipShape(Capsule())
                            }
                        }
                        Text(opcion.nombre).font(.footnote).fontWeight(.semibold)
                    }
                    .foregroundStyle(pestana == opcion ? Tema.lima : Tema.tenue)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .tocableEntero()
                }
                .buttonStyle(.plain)
                .seleccionado(pestana == opcion)
            }
        }
        .padding(.horizontal, 4)
        .background(Tema.barra)
        .background(Tema.barra, ignoresSafeAreaEdges: .bottom)
    }

}

/// Pestaña que necesita cuenta, vista sin cuenta: cuenta qué hay y ofrece crearla.
struct SinCuentaView: View {
    let pestana: Pestana
    @Environment(Sesion.self) var sesion

    private var texto: String {
        switch pestana {
        case .perfil: return "Tu puesto, tus partidos, tu tarjeta de jugador y tus amigos."
        case .crear: return "Armá un partido y conseguí los que te faltan, con aviso a los de tu zona."
        case .competir: return "Torneos con tabla, fixture y ranking de la temporada."
        case .avisos: return "Pedidos, respuestas y chats de tus partidos."
        case .mapa: return ""
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Icono(nombre: pestana.icono, tamano: 44.0, color: Tema.lima)
            Text(pestana.nombre).font(Tema.titular(32))
            Text(texto).multilineTextAlignment(.center).foregroundStyle(Tema.tenue)
            BotonPrincipal(texto: "Crear cuenta gratis") { sesion.crearCuentaDesdeVisitante(partido: nil) }
            Spacer()
        }
        .foregroundStyle(Color.white)
        .padding(28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
