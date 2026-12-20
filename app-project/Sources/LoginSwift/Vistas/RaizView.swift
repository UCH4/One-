import SwiftUI

enum Pestana: Int, CaseIterable, Identifiable, Hashable {
    case perfil, mapa, crear, avisos

    var id: Int { rawValue }

    var nombre: String {
        switch self {
        case .perfil: return "Perfil"
        case .mapa: return "Mapa"
        case .crear: return "Crear"
        case .avisos: return "Avisos"
        }
    }

    var icono: String {
        switch self {
        case .perfil: return "person.fill"
        case .mapa: return "mappin.circle.fill"
        case .crear: return "plus.circle.fill"
        case .avisos: return "bell.fill"
        }
    }
}

enum Ruta: Hashable {
    case detalle(String)
    case chat(String)
    /// Perfil de quien mandó la solicitud con ese id.
    case solicitante(String)
    case ajustes
}

struct RaizView: View {
    @Bindable var tienda: Tienda
    @State private var pestana: Pestana = .perfil
    @State private var camino: [Ruta] = []

    var body: some View {
        NavigationStack(path: $camino) {
            VStack(spacing: 0) {
                paginas
                barra
            }
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .sinBarraDeNavegacion()
            .navigationDestination(for: Ruta.self) { ruta in
                switch ruta {
                case .detalle(let id): DetalleView(partidoId: id, abrir: abrir)
                case .chat(let id): ChatView(partidoId: id)
                case .solicitante(let id): SolicitanteView(solicitudId: id)
                case .ajustes: AjustesView()
                }
            }
        }
        .environment(tienda)
        .alert("Algo falló", isPresented: Binding(get: { !tienda.aviso.isEmpty }, set: { if !$0 { tienda.aviso = "" } })) {
            Button("Entendido") { tienda.aviso = "" }
        } message: {
            Text(tienda.aviso)
        }
    }

    private func abrir(_ ruta: Ruta) {
        camino.append(ruta)
    }

    private var paginas: some View {
        TabView(selection: $pestana) {
            PerfilView(abrir: abrir).tag(Pestana.perfil)
            BuscarView(abrir: abrir).tag(Pestana.mapa)
            CrearView(abrir: abrir).tag(Pestana.crear)
            AvisosView(abrir: abrir).tag(Pestana.avisos)
        }
        .deslizable()
        .onChange(of: pestana) { cerrarTeclado() }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var barra: some View {
        HStack(spacing: 0) {
            ForEach(Pestana.allCases) { opcion in
                Button {
                    withAnimation { pestana = opcion }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: opcion.icono).font(.title3)
                        Text(texto(opcion)).font(.footnote).fontWeight(.semibold)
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
        .padding(.horizontal, 12)
        .background(Tema.barra)
        .background(Tema.barra, ignoresSafeAreaEdges: .bottom)
    }

    private func texto(_ opcion: Pestana) -> String {
        let pendientes = tienda.pedidosPorResponder.count
        return opcion == .avisos && pendientes > 0 ? "\(opcion.nombre) (\(pendientes))" : opcion.nombre
    }
}
