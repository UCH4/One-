import SwiftUI

/// En el partido, para quien organiza: "Buscar jugadores" abre la lista de los que están cerca y juegan de lo que falta.
struct BuscarJugadoresBoton: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var abierto: Bool = false

    var body: some View {
        if tienda.esMio(partido) && !partido.cancelado && partido.fecha > Date()
            && !partido.privado && partido.grupoId.isEmpty && !Disponibles.faltan(partido).isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Buscar jugadores").font(.headline)
                Text("Mirá quiénes están cerca de la cancha y juegan de lo que te falta, e invitalos directo.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                BotonSecundario(texto: "Ver jugadores cerca", fondo: Tema.fondo) { abierto = true }
                    #if DEBUG && !SKIP
                    // Modo demo para reels: abre la lista sola.
                    .task {
                        guard ProcessInfo.processInfo.arguments.contains("-demoNovedades") else { return }
                        try? await Task.sleep(nanoseconds: 2_000_000_000)
                        abierto = true
                    }
                    #endif
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .sheet(isPresented: $abierto) {
                NavigationStack { BuscarJugadoresView(partidoId: partido.id) }
            }
        }
    }
}

/// La lista: foto, nombre, puesto, a cuántos km (redondeado) y el botón para invitar.
struct BuscarJugadoresView: View {
    let partidoId: String
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    @State private var jugadores: [JugadorCerca] = []
    @State private var cargando: Bool = true
    @State private var invitando: String = ""
    @State private var problema: String = ""

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 10) {
                if !problema.isEmpty {
                    Text(problema).font(.footnote).foregroundStyle(Color.orange)
                }
                if cargando {
                    Esqueleto(filas: 5)
                } else if jugadores.isEmpty {
                    Vacio(titulo: "No hay nadie disponible cerca", detalle: "Probá con \"Avisar a los de la zona\": les llega a los que tienen prendido el aviso.")
                } else {
                    Text("Solo aparecen los que eligieron estar en esta lista. Cada uno recibe como mucho \(Disponibles.porDia) invitaciones por día.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    ForEach(jugadores) { jugador in
                        fila(jugador)
                    }
                }
            }
            .padding(16)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Jugadores cerca")
        .tituloChico()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { cerrar() } }
        }
        .task { await cargar() }
    }

    private func fila(_ jugador: JugadorCerca) -> some View {
        let invitado: Bool = tienda.partido(partidoId)?.invitados[jugador.id] != nil
        return HStack(spacing: 12) {
            Avatar(uid: jugador.id, nombre: jugador.perfil.nombre, tamano: 46.0)
            VStack(alignment: .leading, spacing: 2) {
                Text(jugador.perfil.nombre).fontWeight(.semibold)
                Text("\(jugador.puesto.nombre) · a \(jugador.km) km").font(.footnote).foregroundStyle(Tema.tenue)
            }
            Spacer()
            if invitado {
                Text("Invitado").font(.footnote.weight(.semibold)).foregroundStyle(Tema.lima)
            } else if invitando == jugador.id {
                ProgressView()
            } else {
                Button("Invitar") { invitar(jugador) }
                    .font(.footnote.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Tema.lima)
                    .foregroundStyle(Color.black)
                    .clipShape(Capsule())
            }
        }
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .animation(.easeInOut(duration: 0.2), value: invitado)
    }

    private func cargar() async {
        guard let partido = tienda.partido(partidoId) else { cargando = false; return }
        jugadores = await tienda.jugadoresCerca(partido)
        withAnimation(.easeOut(duration: 0.25)) { cargando = false }
    }

    private func invitar(_ jugador: JugadorCerca) {
        guard let partido = tienda.partido(partidoId) else { return }
        invitando = jugador.id
        problema = ""
        Task { @MainActor in
            if let motivo = await tienda.invitarCerca(partido, jugador) { problema = motivo }
            invitando = ""
        }
    }
}
