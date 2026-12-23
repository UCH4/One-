import SwiftUI

// Cuarta pestaña: avisos y chats.
struct AvisosView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // 0 es "Avisos", 1 es "Chats" y 2 es "Ideas".
    @State private var solapa: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Avisos y chats").font(Tema.titular(36))
                Solapas(nombres: ["Avisos", tienda.chatsSinLeer > 0 ? "Chats (\(tienda.chatsSinLeer))" : "Chats", "Ideas"], elegida: $solapa)
                if solapa == 0 { avisos } else if solapa == 1 { chats } else { IdeasView() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
    }

    @ViewBuilder private var avisos: some View {
        // Sin nada para mostrar.
        if tienda.pedidosPorResponder.isEmpty && tienda.respuestas.isEmpty && tienda.cancelados.isEmpty && tienda.cambiados.isEmpty {
            Vacio(titulo: "No hay avisos", detalle: "Acá vas a ver los pedidos para sumarse y las respuestas.")
        } else {
            VStack(spacing: 10) {
                // Pedidos que tengo que responder, destacados.
                ForEach(tienda.pedidosPorResponder) { pedido in
                    fila("\(pedido.jugadorNombre) quiere sumarse", "De \(pedido.posicion.nombre.lowercased()) en \(nombre(pedido.partidoId)). Tocá para ver su perfil.", nuevo: true) {
                        abrir(.solicitante(pedido.id))
                    }
                }
                // Partidos a los que les cambiaron la fecha o la cancha.
                ForEach(tienda.cambiados) { partido in
                    fila("Cambió \(partido.direccion)", "Ahora es \(Fechas.dia(partido.fecha)) a las \(Fechas.hora(partido.fecha)). Tocá para ver el detalle.", nuevo: true) {
                        abrir(.detalle(partido.id))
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

    // Todos los chats juntos: partidos, amigos y grupos.
    @ViewBuilder private var chats: some View {
        if tienda.conChat.isEmpty && tienda.amigos.isEmpty && tienda.grupos.isEmpty {
            Vacio(titulo: "No hay chats", detalle: "Se abre uno por cada partido que creás o en el que te aceptan, y uno con cada amigo y cada grupo.")
        } else {
            VStack(alignment: .leading, spacing: 10) {
                if !tienda.conChat.isEmpty {
                    Text("Partidos").font(.headline)
                    ForEach(tienda.conChat) { partido in
                        let nuevos = tienda.sinLeer(partido.id)
                        fila(nuevos > 0 ? "\(partido.direccion) (\(nuevos))" : partido.direccion, ultimo(partido.id), nuevo: nuevos > 0) { abrir(.chat(partido.id)) }
                    }
                }
                if !tienda.grupos.isEmpty {
                    Text("Grupos").font(.headline).padding(.top, 6)
                    ForEach(tienda.grupos, id: \.id) { grupo in
                        fila(grupo.nombre, vistaPrevia(tienda.mensajesGrupo(grupo.id), "\(grupo.miembros.count) integrantes"), nuevo: false) { abrir(.chatGrupo(grupo.id)) }
                    }
                }
                if !tienda.amigos.isEmpty {
                    Text("Amigos").font(.headline).padding(.top, 6)
                    ForEach(tienda.amigos) { amigo in
                        fila(amigo.nombre, vistaPrevia(tienda.mensajesAmigo(amigo.id), "Chat privado"), nuevo: false) { abrir(.chatAmigo(amigo.id)) }
                    }
                }
            }
        }
    }

    // Último mensaje de un chat de amigo o grupo; si todavía no se abrió, un texto fijo.
    private func vistaPrevia(_ mensajes: [Mensaje], _ siNoHay: String) -> String {
        guard let mensaje = mensajes.last else { return siNoHay }
        return "\(mensaje.autorId == tienda.perfil.id ? "Vos" : mensaje.autorNombre): \(mensaje.texto)"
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
    // Id del partido, o del torneo si esTorneo.
    let partidoId: String
    var esTorneo: Bool = false
    // Chat privado: partidoId es el id del amigo.
    var esAmigo: Bool = false
    // Chat de un grupo fijo: partidoId es el id del grupo.
    var esGrupo: Bool = false
    @Environment(Tienda.self) var tienda
    // Mensaje que se está escribiendo.
    @State private var texto: String = ""

    var body: some View {
        VStack(spacing: 0) {
            // Permite mover la lista hasta un mensaje.
            ScrollViewReader { lector in
                ScrollView {
                    VStack(spacing: 10) {
                        if mensajes.isEmpty {
                            Vacio(titulo: "Sin mensajes todavía", detalle: esGrupo ? "Lo ven todos los del grupo." : esAmigo ? "Solo lo ven ustedes dos." : (esTorneo ? "Escribí el primero: armá equipo o coordiná las fechas." : "Escribí el primero para coordinar el partido."))
                        }
                        ForEach(mensajes) { mensaje in
                            // id marca cada mensaje, para poder ir hasta él.
                            burbuja(mensaje).id(mensaje.id)
                        }
                    }
                    .padding(16)
                }
                // Cuando llega uno nuevo, baja hasta el final.
                .onChange(of: mensajes.count) { _, _ in
                    // Lo que llega con el chat abierto ya está leído.
                    if !esTorneo && !esAmigo && !esGrupo { tienda.marcarLeido(partidoId) }
                    if let ultimo = mensajes.last {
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
                    if esGrupo {
                        tienda.enviarGrupo(texto, a: partidoId)
                    } else if esAmigo {
                        tienda.enviarAmigo(texto, a: partidoId)
                    } else if esTorneo {
                        tienda.enviarTorneo(texto, a: partidoId)
                    } else {
                        tienda.enviar(texto, a: partidoId)
                    }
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
        .navigationTitle(titulo)
        .tituloChico()
        // El chat del torneo se escucha solo mientras está abierto.
        .onAppear {
            if esGrupo {
                tienda.abrirChatGrupo(partidoId)
            } else if esAmigo {
                tienda.abrirChatAmigo(partidoId)
            } else if esTorneo {
                tienda.abrirChatTorneo(partidoId)
            } else {
                tienda.marcarLeido(partidoId)
            }
        }
        .onDisappear {
            if esAmigo { tienda.cerrarChatAmigo(partidoId) }
            if esGrupo { tienda.cerrarChatGrupo(partidoId) }
            if esTorneo { tienda.cerrarChatTorneo(partidoId) }
        }
    }

    private var titulo: String {
        if esGrupo { return tienda.grupo(partidoId)?.nombre ?? "Grupo" }
        if esAmigo { return tienda.nombreAmigo(partidoId) }
        if esTorneo { return tienda.torneo(partidoId)?.nombre ?? "Torneo" }
        return tienda.partido(partidoId)?.direccion ?? "Chat"
    }

    private var mensajes: [Mensaje] {
        if esGrupo { return tienda.mensajesGrupo(partidoId) }
        if esAmigo { return tienda.mensajesAmigo(partidoId) }
        return esTorneo ? tienda.mensajesTorneo(partidoId) : tienda.mensajes(partidoId)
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
                    MenuModeracion(usuarioId: mensaje.autorId, nombre: mensaje.autorNombre, contexto: (esAmigo ? "amigo:" : (esTorneo ? "torneo:" : "chat:")) + partidoId, etiqueta: mensaje.autorNombre)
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
