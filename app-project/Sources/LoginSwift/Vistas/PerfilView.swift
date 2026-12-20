import SwiftUI

struct PerfilView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @State private var solapa: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tienda.perfil.nombre).font(Tema.titular(36))
                        Text("\(tienda.perfil.zona), hasta \(tienda.perfil.radioKm) km")
                            .foregroundStyle(Tema.tenue)
                    }
                    Spacer()
                    Button {
                        abrir(.ajustes)
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                            .foregroundStyle(Color.white)
                            .frame(width: 46, height: 46)
                            .background(Tema.panel)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Configurar perfil")
                }
                PuestosView(puestos: tienda.perfil.puestos) { tienda.tocarPuesto($0, $1) }
                Solapas(nombres: ["Me uní (\(tienda.unidos.count))", "Creé (\(tienda.creados.count))"], elegida: $solapa)
                lista
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
    }

    private var partidos: [Partido] {
        solapa == 0 ? tienda.unidos : tienda.creados
    }

    @ViewBuilder private var lista: some View {
        if partidos.isEmpty {
            Vacio(
                titulo: solapa == 0 ? "Todavía no te uniste a ninguno" : "Todavía no creaste partidos",
                detalle: solapa == 0 ? "Buscá uno cerca en la pestaña Mapa." : "Armá el primero en la pestaña Crear."
            )
        } else {
            VStack(spacing: 10) {
                ForEach(partidos) { partido in
                    Button {
                        abrir(.detalle(partido.id))
                    } label: {
                        FilaPartido(partido: partido, titulo: partido.direccion, estado: estado(partido))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func estado(_ partido: Partido) -> String {
        if partido.cancelado { return "Se canceló" }
        if tienda.esMio(partido) { return tienda.titulo(partido) }
        return tienda.miSolicitud(partido.id)?.estado == .aceptada ? "Confirmado" : "Esperando al organizador"
    }
}

struct AjustesView: View {
    @Environment(Tienda.self) var tienda
    @Environment(Sesion.self) var sesion
    @Environment(\.dismiss) var dismiss
    @State private var borrador: Perfil? = nil
    @State private var confirmarReinicio: Bool = false
    @State private var elegirZona: Bool = false

    private var perfil: Perfil { borrador ?? tienda.perfil }

    private func cambiarRadio(_ km: Int) {
        var p = perfil
        p.radioKm = min(50, max(1, p.radioKm + km))
        borrador = p
    }

    var body: some View {
        Form {
            Section("Jugador") {
                TextField("Nombre", text: Binding(get: { perfil.nombre }, set: { var p = perfil; p.nombre = $0; borrador = p }))
                TextField("Cómo jugás, en una frase", text: Binding(get: { perfil.presentacion }, set: { var p = perfil; p.presentacion = String($0.prefix(200)); borrador = p }))
            }
            .listRowBackground(Tema.panel)
            Section("Dónde buscar") {
                Button {
                    elegirZona = true
                } label: {
                    HStack {
                        Text("Zona").foregroundStyle(Color.white)
                        Spacer()
                        Text(perfil.zona).foregroundStyle(Tema.lima)
                    }
                }
                Stepper("Cerca es hasta \(perfil.radioKm) km", onIncrement: { cambiarRadio(1) }, onDecrement: { cambiarRadio(-1) })
            }
            .listRowBackground(Tema.panel)
            Section("Cómo llegar") {
                Picker("Abrir con", selection: Binding(get: { perfil.appMapas }, set: { var p = perfil; p.appMapas = $0; borrador = p })) {
                    ForEach(AppMapas.allCases) { Text($0.nombre).tag($0) }
                }
            }
            .listRowBackground(Tema.panel)
            if tienda.conCuenta {
                Section("Cuenta") {
                    Text(sesion.mail)
                    Button("Cerrar sesión") { sesion.salir() }
                }
                .listRowBackground(Tema.panel)
            } else {
                Section("Versión de prueba") {
                    Button("Restaurar partidos de prueba") { confirmarReinicio = true }
                }
                .listRowBackground(Tema.panel)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Configurar perfil")
        .sheet(isPresented: $elegirZona) {
            ElegirZonaView(actual: Lugar(nombre: "", detalle: "", zona: perfil.zona, punto: perfil.punto)) { lugar in
                var p = perfil
                p.zona = String((lugar.zona.isEmpty ? "Zona marcada" : lugar.zona).prefix(60))
                p.punto = lugar.punto
                borrador = p
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar") {
                    var nuevo = perfil
                    nuevo.nombre = String(nuevo.nombre.trimmingCharacters(in: .whitespaces).prefix(40))
                    tienda.guardarPerfil(nuevo)
                    dismiss()
                }
                .disabled(perfil.nombre.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .confirmationDialog("Se borran los partidos y mensajes que creaste", isPresented: $confirmarReinicio, titleVisibility: .visible) {
            Button("Restaurar", role: .destructive) { tienda.restaurarDatosDePrueba() }
            Button("Volver", role: .cancel) { }
        }
    }
}
