import SwiftUI

struct AvisosView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @State private var solapa: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Avisos y chats").font(Tema.titular(36))
                Solapas(nombres: ["Avisos", "Chats (\(tienda.conChat.count))"], elegida: $solapa)
                if solapa == 0 { avisos } else { chats }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
    }

    @ViewBuilder private var avisos: some View {
        if tienda.pedidosPorResponder.isEmpty && tienda.respuestas.isEmpty && tienda.cancelados.isEmpty {
            Vacio(titulo: "No hay avisos", detalle: "Acá vas a ver los pedidos para sumarse y las respuestas.")
        } else {
            VStack(spacing: 10) {
                ForEach(tienda.pedidosPorResponder) { pedido in
                    fila("\(pedido.jugadorNombre) quiere sumarse", "De \(pedido.posicion.nombre.lowercased()) en \(nombre(pedido.partidoId)). Tocá para ver su perfil.", nuevo: true) {
                        abrir(.solicitante(pedido.id))
                    }
                }
                ForEach(tienda.cancelados) { partido in
                    fila("Se canceló \(partido.direccion)", "Era \(Fechas.dia(partido.fecha)) a las \(Fechas.hora(partido.fecha)).", nuevo: false) {
                        abrir(.detalle(partido.id))
                    }
                }
                ForEach(tienda.respuestas) { respuesta in
                    fila(
                        respuesta.estado == .aceptada ? "Te aceptaron" : "No te aceptaron",
                        "\(nombre(respuesta.partidoId)), de \(respuesta.posicion.nombre.lowercased()).", nuevo: false
                    ) {
                        abrir(.detalle(respuesta.partidoId))
                    }
                }
            }
        }
    }

    @ViewBuilder private var chats: some View {
        if tienda.conChat.isEmpty {
            Vacio(titulo: "No hay chats", detalle: "Se abre uno por cada partido que creás o en el que te aceptan.")
        } else {
            VStack(spacing: 10) {
                ForEach(tienda.conChat) { partido in
                    fila(partido.direccion, ultimo(partido.id), nuevo: false) { abrir(.chat(partido.id)) }
                }
            }
        }
    }

    private func nombre(_ partidoId: String) -> String {
        tienda.partido(partidoId)?.direccion ?? "un partido"
    }

    private func ultimo(_ partidoId: String) -> String {
        guard let mensaje = tienda.mensajes(partidoId).last else { return "Sin mensajes todavía" }
        return "\(mensaje.autorId == tienda.perfil.id ? "Vos" : mensaje.autorNombre): \(mensaje.texto)"
    }

    private func fila(_ titulo: String, _ detalle: String, nuevo: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(titulo).font(.headline).foregroundStyle(nuevo ? Tema.lima : Color.white)
                    Text(detalle)
                        .font(.subheadline)
                        .foregroundStyle(Tema.tenue)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
            }
            .padding(14)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

struct ChatView: View {
    let partidoId: String
    @Environment(Tienda.self) var tienda
    @State private var texto: String = ""

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { lector in
                ScrollView {
                    VStack(spacing: 10) {
                        if tienda.mensajes(partidoId).isEmpty {
                            Vacio(titulo: "Sin mensajes todavía", detalle: "Escribí el primero para coordinar el partido.")
                        }
                        ForEach(tienda.mensajes(partidoId)) { mensaje in
                            burbuja(mensaje).id(mensaje.id)
                        }
                    }
                    .padding(16)
                }
                .onChange(of: tienda.mensajes(partidoId).count) { _, _ in
                    if let ultimo = tienda.mensajes(partidoId).last {
                        withAnimation { lector.scrollTo(ultimo.id) }
                    }
                }
            }
            HStack(spacing: 10) {
                TextField("Escribí un mensaje", text: $texto, prompt: Text("Escribí un mensaje").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .frame(height: Tema.altoCampo)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Button {
                    tienda.enviar(texto, a: partidoId)
                    texto = ""
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundStyle(Tema.barra)
                        .frame(width: 48, height: 48)
                        .background(Tema.lima)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Enviar")
            }
            .padding(12)
            .background(Tema.barra, ignoresSafeAreaEdges: .bottom)
        }
        .foregroundStyle(Color.white)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle(tienda.partido(partidoId)?.direccion ?? "Chat")
        .tituloChico()
    }

    private func burbuja(_ mensaje: Mensaje) -> some View {
        let mio = mensaje.autorId == tienda.perfil.id
        return HStack {
            if mio { Spacer(minLength: 48) }
            VStack(alignment: .leading, spacing: 3) {
                if !mio {
                    Text(mensaje.autorNombre).font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                }
                Text(mensaje.texto).foregroundStyle(mio ? Tema.barra : Color.white)
            }
            .padding(12)
            .background(mio ? Tema.lima : Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            if !mio { Spacer(minLength: 48) }
        }
    }
}
