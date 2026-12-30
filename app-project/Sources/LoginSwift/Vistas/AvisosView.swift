import SwiftUI

// Cuarta pestaña: avisos y chats.
struct AvisosView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // 0 es "Avisos", 1 es "Chats" y 2 es "Ideas".
    @State private var solapa: Int = 0
    // Chats: lo buscado y qué secciones están desplegadas.
    @State private var busqueda: String = ""
    @State private var verPartidos: Bool = true
    @State private var verGrupos: Bool = true
    @State private var verAmigos: Bool = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Avisos y chats").font(Tema.titular(36))
                Solapas(nombres: ["Avisos", tienda.chatsSinLeer > 0 ? "Chats (\(tienda.chatsSinLeer))" : "Chats", "Amigos", "Ideas"], elegida: $solapa)
                    .onChange(of: tienda.solapaAvisosDemo) { _, nueva in if nueva >= 0 { withAnimation { solapa = nueva } } }
                if solapa == 0 { avisos } else if solapa == 1 { chats } else if solapa == 2 { FeedView(abrir: abrir) } else { IdeasView() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
    }

    @ViewBuilder private var avisos: some View {
        // Sin nada para mostrar.
        if tienda.pedidosPorResponder.isEmpty && tienda.invitacionesAPartidos.isEmpty && tienda.respuestas.isEmpty && tienda.cancelados.isEmpty && tienda.cambiados.isEmpty {
            Vacio(titulo: "No hay avisos", detalle: "Acá vas a ver los pedidos para sumarse y las respuestas.")
        } else {
            VStack(spacing: 10) {
                // Pedidos que tengo que responder, destacados.
                ForEach(tienda.pedidosPorResponder) { pedido in
                    fila(pedido.alquilado ? "\(pedido.jugadorNombre) viene como refuerzo" : "\(pedido.jugadorNombre) quiere sumarse", "De \(pedido.posicion.nombre.lowercased()) en \(nombre(pedido.partidoId)). Tocá para ver su perfil.", nuevo: true) {
                        abrir(.solicitante(pedido.id))
                    }
                }
                // Me invitaron a un partido (desde "Buscar jugadores" o un amigo) y todavía hay lugar.
                ForEach(tienda.invitacionesAPartidos) { partido in
                    fila("\(partido.organizadorNombre) te invita a jugar", "De \(Posicion(rawValue: partido.invitados[tienda.perfil.id] ?? "")?.nombre.lowercased() ?? "jugador") en \(partido.direccion), \(Fechas.dia(partido.fecha)) a las \(Fechas.hora(partido.fecha)). Tocá para sumarte.", nuevo: true) {
                        abrir(.detalle(partido.id))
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

    // Todos los chats juntos: partidos, grupos y amigos, con buscador y secciones que se pliegan.
    @ViewBuilder private var chats: some View {
        if tienda.conChat.isEmpty && tienda.amigos.isEmpty && tienda.grupos.isEmpty {
            Vacio(titulo: "No hay chats", detalle: "Se abre uno por cada partido que creás o en el que te aceptan, y uno con cada amigo y cada grupo.")
        } else {
            let partidos = tienda.conChat.filter { coincide($0.direccion + " " + $0.zona + " " + $0.equipo) }
            let grupos = tienda.grupos.filter { coincide($0.nombre) }
            let amigos = tienda.amigos.filter { coincide($0.nombre) }
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Icono(nombre: "magnifyingglass", tamano: 16.0, color: Tema.tenue)
                    TextField("Buscar chat", text: $busqueda, prompt: Text("Buscar partido, grupo o amigo").foregroundStyle(Tema.tenue))
                    if !busqueda.isEmpty {
                        Button("Borrar") { busqueda = "" }.font(.footnote).foregroundStyle(Tema.lima)
                    }
                }
                .padding(12)
                .background(Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                if partidos.isEmpty && grupos.isEmpty && amigos.isEmpty {
                    Text("No hay chats con \"\(busqueda)\".").font(.subheadline).foregroundStyle(Tema.tenue)
                }
                if !partidos.isEmpty {
                    let sinLeer = partidos.reduce(0) { $0 + tienda.sinLeer($1.id) }
                    encabezado("Partidos", cantidad: partidos.count, sinLeer: sinLeer, abierta: verPartidos) { verPartidos.toggle() }
                    if verPartidos || !busqueda.isEmpty {
                        ForEach(partidos) { partido in
                            let nuevos = tienda.sinLeer(partido.id)
                            let titulo = "\(partido.direccion) · \(Fechas.dia(partido.fecha))"
                            fila(nuevos > 0 ? "\(titulo) (\(nuevos))" : titulo, ultimo(partido.id), nuevo: nuevos > 0) { abrir(.chat(partido.id)) }
                        }
                    }
                }
                if !grupos.isEmpty {
                    encabezado("Grupos", cantidad: grupos.count, sinLeer: 0, abierta: verGrupos) { verGrupos.toggle() }
                    if verGrupos || !busqueda.isEmpty {
                        ForEach(grupos, id: \.id) { grupo in
                            fila(grupo.nombre, vistaPrevia(tienda.mensajesGrupo(grupo.id), "\(grupo.miembros.count) integrantes"), nuevo: false) { abrir(.chatGrupo(grupo.id)) }
                        }
                    }
                }
                // Atajo a los grupos (antes solo se llegaba desde Perfil → Amigos).
                if busqueda.isEmpty {
                    fila(grupos.isEmpty ? "Armá un grupo con los de siempre" : "Mis grupos", "Partidos fijos, encuestas y votar el día del partido.", nuevo: false) { abrir(.grupos) }
                }
                if !amigos.isEmpty {
                    encabezado("Amigos", cantidad: amigos.count, sinLeer: 0, abierta: verAmigos) { verAmigos.toggle() }
                    if verAmigos || !busqueda.isEmpty {
                        ForEach(amigos) { amigo in
                            fila(amigo.nombre, vistaPrevia(tienda.mensajesAmigo(amigo.id), "Chat privado"), nuevo: false) { abrir(.chatAmigo(amigo.id)) }
                        }
                    }
                }
            }
        }
    }

    /// El título de cada sección: se toca para plegarla o desplegarla.
    private func encabezado(_ titulo: String, cantidad: Int, sinLeer: Int, abierta: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                Text(titulo).font(.headline).foregroundStyle(Color.white)
                Text("\(cantidad)").font(.subheadline).foregroundStyle(Tema.tenue)
                if sinLeer > 0 {
                    Text("\(sinLeer) sin leer").font(.caption).fontWeight(.bold).foregroundStyle(Tema.barra)
                        .padding(.horizontal, 8).frame(height: 22).background(Tema.lima).clipShape(Capsule())
                }
                Spacer()
                Image(systemName: abierta ? "chevron.up" : "chevron.down").foregroundStyle(Tema.tenue)
            }
            .padding(.top, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
    }

    /// Si un texto coincide con lo buscado, sin importar mayúsculas ni tildes.
    private func coincide(_ texto: String) -> Bool {
        let buscado = busqueda.trimmingCharacters(in: .whitespacesAndNewlines)
        if buscado.isEmpty { return true }
        return Busqueda.normalizar(texto).contains(Busqueda.normalizar(buscado))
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
    // Chat de grupo: ventana para armar una encuesta o votación de día y hora.
    @State private var nuevaEncuesta: Bool = false
    @State private var verEncuestas: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Grupo: barra fija con la encuesta más nueva. No se mueve con los mensajes ni los tapa; al tocarla se vota.
            if esGrupo, let encuesta = tienda.encuestas(partidoId).first {
                Button { verEncuestas = true } label: {
                    HStack(spacing: 10) {
                        Icono(nombre: "calendar", tamano: 18.0, color: Tema.lima)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(encuesta.pregunta).font(.subheadline).fontWeight(.semibold).lineLimit(1)
                            Text(encuesta.votos[tienda.perfil.id] == nil ? "Tocá para votar · \(encuesta.votos.count) votos" : "Ya votaste · \(encuesta.votos.count) votos")
                                .font(.caption).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        Text("Ver").font(.footnote).fontWeight(.bold).foregroundStyle(Tema.lima)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Tema.panel)
                }
                .buttonStyle(.plain)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            // Permite mover la lista hasta un mensaje.
            ScrollViewReader { lector in
                ScrollView {
                    // Lazy: dibuja solo los mensajes que se ven (en Android, chats largos andan mucho más fluidos).
                    LazyVStack(spacing: 10) {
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
                // Grupo: botón para armar una encuesta o votar el día del partido.
                if esGrupo {
                    Button { nuevaEncuesta = true } label: {
                        Icono(nombre: "calendar", tamano: 20.0, color: Tema.lima)
                            .frame(width: 48, height: 48)
                            .background(Tema.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Encuesta o votar el día")
                }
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
        .sheet(isPresented: $nuevaEncuesta) { NuevaEncuestaView(grupoId: partidoId) }
        .onChange(of: tienda.demoVerEncuesta) { _, abrir in verEncuestas = abrir }
        .sheet(isPresented: $verEncuestas) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(tienda.encuestas(partidoId)) { encuesta in TarjetaEncuesta(encuesta: encuesta) }
                    }
                    .padding(16)
                }
                .foregroundStyle(Color.white)
                .background(Tema.fondo, ignoresSafeAreaEdges: .all)
                .navigationTitle("Encuestas")
                .tituloChico()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { verEncuestas = false } }
                    ToolbarItem(placement: .confirmationAction) { Button("Nueva") {
                        verEncuestas = false
                        // Espera a que se cierre esta ventana antes de abrir la otra.
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 450_000_000)
                            nuevaEncuesta = true
                        }
                    } }
                }
            }
        }
        .onAppear {
            if esGrupo {
                tienda.abrirChatGrupo(partidoId)
                tienda.seguirEncuestas(partidoId)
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
            if esGrupo {
                tienda.cerrarChatGrupo(partidoId)
                tienda.dejarEncuestas(partidoId)
            }
            if esTorneo { tienda.cerrarChatTorneo(partidoId) }
        }
    }

    private var titulo: String {
        if esGrupo { return tienda.grupo(partidoId)?.nombre ?? "Grupo" }
        if esAmigo { return tienda.nombreAmigo(partidoId) }
        if esTorneo { return tienda.torneo(partidoId)?.nombre ?? "Torneo" }
        return tienda.partido(partidoId)?.direccion ?? "Chat"
    }

    private var tipoChat: String { esGrupo ? "grupo" : esAmigo ? "amigo" : esTorneo ? "torneo" : "partido" }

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
                if !mensaje.resumenReacciones.isEmpty {
                    Text(mensaje.resumenReacciones).font(.caption).foregroundStyle(mio ? Tema.barra : Tema.tenue)
                }
            }
            .padding(12)
            .background(mio ? Tema.lima : Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            // Mantener apretado: reaccionar o copiar el texto. Los links no se abren desde el chat (pueden ser estafas),
            // pero se pueden copiar y pegar en el navegador.
            .contextMenu {
                ForEach(Mensaje.emojis, id: \.self) { emoji in
                    Button((mensaje.reacciones?[tienda.perfil.id] == emoji ? "Sacar " : "") + emoji) {
                        tienda.reaccionar(mensaje, emoji, tipo: tipoChat, chatId: partidoId)
                    }
                }
                Button("Copiar") { Portapapeles.copiar(mensaje.texto) }
            }
            if !mio { Spacer(minLength: 48) }
        }
    }
}
