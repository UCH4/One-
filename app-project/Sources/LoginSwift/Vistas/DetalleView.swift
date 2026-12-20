import SwiftUI

struct DetalleView: View {
    let partidoId: String
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @Environment(\.openURL) var openURL
    @State private var confirmar: Bool = false

    var body: some View {
        ScrollView {
            if let partido = tienda.partido(partidoId) {
                contenido(partido)
            } else {
                Vacio(titulo: "Este partido ya no existe", detalle: "El organizador lo canceló.")
            }
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Partido")
        .tituloChico()
    }

    private func contenido(_ partido: Partido) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MapaView(
                puntos: [PuntoMapa(id: partido.id, lugar: partido.lugar, texto: Fechas.hora(partido.fecha), destacado: true)],
                centro: partido.lugar, km: 1.5, interactivo: false
            )
            .frame(height: 230)
            VStack(alignment: .leading, spacing: 14) {
                Text(estado(partido)).font(.headline).foregroundStyle(Tema.lima)
                Text(partido.direccion).font(Tema.titular(36))
                VStack(spacing: 0) {
                    dato("Cuándo", "\(Fechas.dia(partido.fecha)), \(Fechas.hora(partido.fecha))")
                    if !partido.zona.isEmpty { dato("Zona", partido.zona) }
                    dato("Formato", partido.formato.nombre)
                    dato("Organiza", tienda.esMio(partido) ? "Vos" : partido.organizadorNombre)
                }
                BotonPrincipal(texto: "Cómo llegar") { navegar(partido, con: tienda.perfil.appMapas) }
                Menu {
                    ForEach(AppMapas.allCases) { app in
                        Button(app.nombre) { navegar(partido, con: app) }
                    }
                } label: {
                    Text("Abrir con otra app").fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                lugares(partido)
                if !partido.cancelado { acciones(partido) }
            }
            .padding(20)
        }
        .foregroundStyle(Color.white)
        .confirmationDialog(
            tienda.esMio(partido) ? "¿Cancelar este partido?" : "¿Bajarte de este partido?",
            isPresented: $confirmar, titleVisibility: .visible
        ) {
            Button(tienda.esMio(partido) ? "Cancelar partido" : "Bajarme", role: .destructive) {
                if tienda.esMio(partido) {
                    dismiss()
                    tienda.cancelar(partidoId)
                } else {
                    tienda.bajarme(partidoId)
                }
            }
            Button("Volver", role: .cancel) { }
        }
    }

    private func estado(_ partido: Partido) -> String {
        if partido.cancelado { return "Se canceló" }
        if tienda.esMio(partido) { return "Lo organizás vos" }
        guard let solicitud = tienda.miSolicitud(partidoId) else { return tienda.titulo(partido) }
        switch solicitud.estado {
        case .aceptada: return "Confirmado"
        case .pendiente: return "Esperando al organizador"
        case .rechazada: return "El organizador no aceptó tu pedido"
        }
    }

    private func dato(_ nombre: String, _ valor: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(nombre).foregroundStyle(Tema.tenue)
                Spacer()
                Text(valor).fontWeight(.semibold)
            }
            .padding(.vertical, 11)
            Rectangle().fill(Tema.linea).frame(height: 1)
        }
    }

    private func navegar(_ partido: Partido, con app: AppMapas) {
        if let url = app.enlace(a: partido.lugar) { openURL(url) }
    }

    private func lugares(_ partido: Partido) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Lugares").font(.headline)
            ForEach(partido.cupos, id: \.posicion) { cupo in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text(cupo.posicion.nombre)
                            if tienda.perfil.puesto(partido.formato) == cupo.posicion {
                                Text("Tu puesto").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                            }
                        }
                        Text(textoLibres(tienda.libres(partido, cupo.posicion), de: cupo.cantidad))
                            .font(.footnote)
                            .foregroundStyle(Tema.tenue)
                    }
                    Spacer()
                    if puedePedir(partido, cupo.posicion) {
                        Button {
                            tienda.pedirLugar(partidoId, posicion: cupo.posicion)
                        } label: {
                            Text("Unirme")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(Tema.barra)
                                .padding(.horizontal, 18)
                                .frame(height: 44)
                                .background(Tema.lima)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Unirme como \(cupo.posicion.nombre.lowercased())")
                    }
                }
                .frame(minHeight: 48)
            }
        }
    }

    private func puedePedir(_ partido: Partido, _ posicion: Posicion) -> Bool {
        !partido.cancelado && !tienda.esMio(partido) && tienda.miSolicitud(partidoId) == nil && partido.fecha > Date() && tienda.libres(partido, posicion) > 0
    }

    private func textoLibres(_ libres: Int, de total: Int) -> String {
        libres == 0 ? "Completo" : "\(libres) de \(total) sin cubrir"
    }

    @ViewBuilder private func acciones(_ partido: Partido) -> some View {
        VStack(spacing: 10) {
            if tienda.esMio(partido) { PedidosView(partidoId: partidoId, abrir: abrir) }
            if tienda.puedeChatear(partido) {
                BotonSecundario(texto: "Abrir chat") { abrir(.chat(partidoId)) }
            }
            if tienda.esMio(partido) {
                BotonSecundario(texto: "Cancelar partido", color: Tema.aviso) { confirmar = true }
            } else if let solicitud = tienda.miSolicitud(partidoId), solicitud.estado != .rechazada {
                BotonSecundario(texto: solicitud.estado == .aceptada ? "Bajarme del partido" : "Retirar pedido", color: Tema.aviso) { confirmar = true }
            }
        }
    }
}
