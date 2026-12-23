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
    case chatGrupo(String)
}

// Pantalla principal, con las pestañas.
struct RaizView: View {
    // @Bindable permite cambiar los datos de la Tienda desde acá.
    @Bindable var tienda: Tienda
    // Pestaña abierta.
    @State private var pestana: Pestana = .perfil
    // Pantallas abiertas una encima de otra. Vacío: se ven las pestañas.
    @State private var camino: [Ruta] = []

    var body: some View {
        // NavigationStack maneja el avanzar y el volver.
        NavigationStack(path: $camino) {
            VStack(spacing: 0) {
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
                case .grupo(let id): GrupoView(grupoId: id, abrir: abrir)
                case .chatGrupo(let id): ChatView(partidoId: id, esTorneo: false, esAmigo: false, esGrupo: true)
                }
            }
        }
        // Comparte la Tienda con todas las pantallas de adentro.
        .environment(tienda)
        // La primera vez, tres pasos para entender la app.
        .sheet(isPresented: Binding(get: { tienda.mostrarBienvenida }, set: { if !$0 { tienda.cerrarBienvenida() } })) {
            BienvenidaView { tienda.cerrarBienvenida() }
        }
        // Después de actualizar, una vez: qué hay de nuevo.
        .sheet(isPresented: Binding(get: { !tienda.mostrarBienvenida && !tienda.novedades.isEmpty }, set: { if !$0 { tienda.cerrarNovedades() } })) {
            NovedadesView(novedades: tienda.novedades, verGuia: {
                tienda.cerrarNovedades()
                tienda.mostrarBienvenida = true
            }) { tienda.cerrarNovedades() }
        }
        // Llegó un enlace de invitación: agrega a ese amigo.
        .task(id: tienda.codigoPendiente) { await tienda.usarCodigoPendiente() }
        // Llegó el enlace de un partido: lo abre.
        .task(id: tienda.partidoPendiente) {
            if let id = await tienda.usarPartidoPendiente() { camino.append(Ruta.detalle(id)) }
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

    // Abre una pantalla: la agrega al final de la pila.
    private func abrir(_ ruta: Ruta) {
        camino.append(ruta)
    }

    // Las cinco páginas.
    private var paginas: some View {
        TabView(selection: $pestana) {
            // tag une cada página con su pestaña.
            PerfilView(abrir: abrir).tag(Pestana.perfil)
            BuscarView(abrir: abrir).tag(Pestana.mapa)
            CrearView(abrir: abrir).tag(Pestana.crear)
            CompetirView(abrir: abrir).tag(Pestana.competir)
            AvisosView(abrir: abrir).tag(Pestana.avisos)
        }
        .deslizable()
        // Al cambiar de pestaña, baja el teclado.
        .onChange(of: pestana) { cerrarTeclado() }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Se ve mientras no hay internet.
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
                    // En Android la animación también movía los botones de la barra: ahí cambia directo
                    // (la página igual se desliza sola).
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
