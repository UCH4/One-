import SwiftUI

// Cuarta pestaña: avisos y chats.
struct AvisosView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // 0 es "Avisos" y 1 es "Chats".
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
        // Sin nada para mostrar.
        if tienda.pedidosPorResponder.isEmpty && tienda.respuestas.isEmpty && tienda.cancelados.isEmpty {
            Vacio(titulo: "No hay avisos", detalle: "Acá vas a ver los pedidos para sumarse y las respuestas.")
        } else {
            VStack(spacing: 10) {
                // Pedidos que tengo que responder, destacados.
                ForEach(tienda.pedidosPorResponder) { pedido in
                    fila("\(pedido.jugadorNombre) quiere sumarse", "De \(pedido.posicion.nombre.lowercased()) en \(nombre(pedido.partidoId)). Tocá para ver su perfil.", nuevo: true) {
                        abrir(.solicitante(pedido.id))
                    }
                }
                // Partidos que se cancelaron.
                ForEach(tienda.cancelados) { partido in
                    fila("Se canceló \(partido.direccion)", "Era \(Fechas.dia(partido.fecha)) a las \(Fechas.hora(partido.fecha)).", nuevo: false) {
                        abrir(.detalle(partido.id))
                    }
                }
                // Respuestas a mis pedidos.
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

    // Un chat por partido.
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

    // Nombre del partido.
    private func nombre(_ partidoId: String) -> String {
        tienda.partido(partidoId)?.direccion ?? "un partido"
    }

    // Último mensaje, para la vista previa.
    private func ultimo(_ partidoId: String) -> String {
        guard let mensaje = tienda.mensajes(partidoId).last else { return "Sin mensajes todavía" }
        return "\(mensaje.autorId == tienda.perfil.id ? "Vos" : mensaje.autorNombre): \(mensaje.texto)"
    }

    // Fila que se repite en avisos y chats.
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

// Chat de un partido.
struct ChatView: View {
    let partidoId: String
    @Environment(Tienda.self) var tienda
    // Mensaje que se está escribiendo.
    @State private var texto: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Permite mover la lista hasta un mensaje.
            ScrollViewReader { lector in
                ScrollView {
                    VStack(spacing: 10) {
                        if tienda.mensajes(partidoId).isEmpty {
                            Vacio(titulo: "Sin mensajes todavía", detalle: "Escribí el primero para coordinar el partido.")
                        }
                        ForEach(tienda.mensajes(partidoId)) { mensaje in
                            // id marca cada mensaje, para poder ir hasta él.
                            burbuja(mensaje).id(mensaje.id)
                        }
                    }
                    .padding(16)
                }
                // Cuando llega uno nuevo, baja hasta el final.
                .onChange(of: tienda.mensajes(partidoId).count) { _, _ in
                    if let ultimo = tienda.mensajes(partidoId).last {
                        withAnimation { lector.scrollTo(ultimo.id) }
                    }
                }
            }
            // Campo para escribir y botón de enviar.
            HStack(spacing: 10) {
                TextField("Escribí un mensaje", text: $texto, prompt: Text("Escribí un mensaje").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 14)
                    .frame(height: Tema.altoCampo)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Button {
                    // Envía y vacía el campo.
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
                // Sin internet queda apagado, y lo escrito no se pierde.
                .disabled(tienda.sinConexion)
                .opacity(tienda.sinConexion ? 0.4 : 1.0)
                .accessibilityLabel("Enviar")
            }
            .padding(12)
            .background(Tema.barra, ignoresSafeAreaEdges: .bottom)
        }
        .foregroundStyle(Color.white)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        // El título es el nombre de la cancha.
        .navigationTitle(tienda.partido(partidoId)?.direccion ?? "Chat")
        .tituloChico()
    }

    // Globo de un mensaje.
    private func burbuja(_ mensaje: Mensaje) -> some View {
        // Los míos van a la derecha en lima, y los demás a la izquierda.
        let mio = mensaje.autorId == tienda.perfil.id
        return HStack {
            // El espacio empuja el globo al otro lado.
            if mio { Spacer(minLength: 48) }
            VStack(alignment: .leading, spacing: 3) {
                // El nombre solo hace falta en los ajenos.
                // Tocar el nombre deja reportar o bloquear.
                if !mio {
                    MenuModeracion(usuarioId: mensaje.autorId, nombre: mensaje.autorNombre, contexto: "chat:\(partidoId)", etiqueta: mensaje.autorNombre)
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
