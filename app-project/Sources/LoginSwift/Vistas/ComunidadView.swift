import SwiftUI

/// Mis amigos: mi código para compartir, agregar con el código de otro y la lista.
struct AmigosView: View {
    @Environment(Tienda.self) var tienda
    // Código que escribe la persona.
    @State private var codigo: String = ""
    // Resultado de la búsqueda.
    @State private var resultado: String = ""
    @State private var buscando: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Amigos").font(Tema.titular(36))
                Text("Chateá con tus amigos y enterate cuando arman un partido. Cuando alguien te agrega con tu enlace o tu código, quedan amigos los dos.")
                    .foregroundStyle(Tema.tenue)
                // Grupos fijos: los de siempre.
                NavigationLink(value: Ruta.grupos) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Grupos").font(.headline)
                            Text(tienda.grupos.isEmpty ? "Armá uno con los de siempre" : "\(tienda.grupos.count) grupos").font(.footnote).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
                    }
                    .foregroundStyle(Color.white)
                    .padding(14)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                tuCodigo
                agregar
                lista
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Amigos")
        .tituloChico()
    }

    // Mi código, grande, con el botón para mandarlo por WhatsApp u otra app.
    @ViewBuilder private var tuCodigo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Tu código").font(.headline)
            Text(tienda.perfil.codigo.isEmpty ? "Se crea al conectarte" : tienda.perfil.codigo)
                .font(Tema.titular(40))
                .foregroundStyle(Tema.lima)
            // ShareLink abre la ventana del sistema para compartir.
            ShareLink(item: tienda.invitacion) {
                Text("Invitar amigos")
                    .fontWeight(.semibold)
                    .foregroundStyle(Tema.barra)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Tema.lima)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(tienda.perfil.codigo.isEmpty)
        }
        .padding(14)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder private var agregar: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Agregar con un código").font(.headline)
            HStack(spacing: 10) {
                TextField("Código", text: $codigo, prompt: Text("Ej.: K7P2QX").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                Button {
                    buscando = true
                    Task {
                        resultado = await tienda.agregarPorCodigo(codigo)
                        if resultado.hasPrefix("Listo") { codigo = "" }
                        buscando = false
                    }
                } label: {
                    Text("Agregar")
                        .fontWeight(.semibold)
                        .foregroundStyle(Tema.barra)
                        .padding(.horizontal, 16)
                        .frame(height: Tema.altoCampo)
                        .background(Tema.lima)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .disabled(buscando || codigo.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            if !resultado.isEmpty {
                Text(resultado).font(.footnote).foregroundStyle(resultado.hasPrefix("Listo") ? Tema.lima : Tema.tenue)
            }
        }
    }

    @ViewBuilder private var lista: some View {
        Text("Tus amigos (\(tienda.amigos.count))").font(.headline)
        if tienda.amigos.isEmpty {
            Text("Todavía no agregaste a nadie. También podés agregar gente desde el ranking, los torneos o el chat.")
                .foregroundStyle(Tema.tenue)
        }
        ForEach(tienda.amigos) { amigo in
            HStack {
                Text(amigo.nombre)
                Spacer()
                // Chat privado con este amigo.
                NavigationLink(value: Ruta.chatAmigo(amigo.id)) {
                    Icono(nombre: "bubble.left.fill", tamano: 18.0, color: Tema.lima).frame(width: 44, height: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Mensaje a \(amigo.nombre)")
                Button {
                    tienda.alternarAmigo(amigo.id, nombre: amigo.nombre)
                } label: {
                    Text("Sacar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
                }
                .buttonStyle(.plain)
            }
            Rectangle().fill(Tema.linea).frame(height: 1)
        }
    }
}

/// Ideas, errores y quejas de los testers. Todos las ven y se pueden sumar.
struct IdeasView: View {
    @Environment(Tienda.self) var tienda
    @State private var tipo: TipoIdea = .idea
    @State private var texto: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("¿Qué mejorarías? ¿Algo no anduvo? Contalo acá: lo leemos todo. Sumate a las ideas de otros con el pulgar.")
                .foregroundStyle(Tema.tenue)
            nueva
            if tienda.ideasVisibles.isEmpty {
                Vacio(titulo: "Todavía no hay ideas", detalle: "Dejá la primera.")
            }
            ForEach(tienda.ideasVisibles) { idea in
                tarjeta(idea)
            }
        }
        .onAppear { tienda.abrirIdeas() }
        .onDisappear { tienda.cerrarIdeas() }
    }

    @ViewBuilder private var nueva: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Un botón por tipo; el elegido en lima.
            HStack(spacing: 8) {
                ForEach(TipoIdea.allCases) { opcion in
                    Button {
                        tipo = opcion
                    } label: {
                        Text(opcion.nombre)
                            .font(.footnote)
                            .fontWeight(.semibold)
                            .foregroundStyle(tipo == opcion ? Tema.barra : Color.white)
                            .padding(.horizontal, 12)
                            .frame(height: 36)
                            .background(tipo == opcion ? Tema.lima : Tema.panel)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            TextField("Escribí tu idea", text: $texto, prompt: Text("Escribí tu idea").foregroundStyle(Tema.tenue))
                .textFieldStyle(.plain)
                .enCampo()
            if Moderacion.ofensivo(texto) {
                Text(Moderacion.aviso).font(.footnote).foregroundStyle(Tema.aviso)
            }
            BotonPrincipal(texto: "Publicar", activo: !texto.trimmingCharacters(in: .whitespaces).isEmpty && !Moderacion.ofensivo(texto) && !tienda.sinConexion) {
                if tienda.publicarIdea(tipo, texto) { texto = "" }
            }
        }
    }

    private func tarjeta(_ idea: Idea) -> some View {
        let mia = idea.autorId == tienda.perfil.id
        let vote = tienda.voteIdea(idea)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Icono(nombre: idea.tipo.icono, tamano: 15.0, color: Tema.lima)
                Text(idea.tipo.nombre).font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                Spacer()
                Text("\(mia ? "Vos" : idea.autorNombre) · \(Fechas.dia(idea.fecha))").font(.footnote).foregroundStyle(Tema.tenue)
                MenuModeracion(usuarioId: idea.autorId, nombre: idea.autorNombre, contexto: "idea:\(idea.id)")
            }
            Text(idea.texto)
            HStack {
                Button {
                    tienda.votar(idea.id)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: vote ? "hand.thumbsup.fill" : "hand.thumbsup")
                        Text("\(idea.votos.count)")
                    }
                    .foregroundStyle(vote ? Tema.lima : Tema.tenue)
                    .frame(minHeight: 40)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(vote ? "Sacar mi voto" : "Sumarme a esta idea")
                Spacer()
                if mia {
                    Button {
                        tienda.borrarIdea(idea.id)
                    } label: {
                        Text("Borrar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Tarjeta con la reputación de alguien.
struct FichaReputacion: View {
    let reputacion: Reputacion

    var body: some View {
        HStack(spacing: 10) {
            Icono(nombre: reputacion.puntos == 0 ? "checkmark.seal.fill" : "exclamationmark.triangle.fill", tamano: 18.0, color: reputacion.puntos <= 2 ? Tema.lima : Tema.aviso)
            VStack(alignment: .leading, spacing: 2) {
                Text(reputacion.titulo).fontWeight(.semibold)
                Text(reputacion.detalle).font(.footnote).foregroundStyle(Tema.tenue)
            }
            Spacer()
        }
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Un paso de la bienvenida.
struct PasoBienvenida: Hashable {
    let icono: String
    let titulo: String
    let texto: String
}

/// Tres pasos para entender la app, la primera vez.
struct BienvenidaView: View {
    let cerrar: () -> Void
    @State private var paso: Int = 0

    private let pasos: [PasoBienvenida] = [
        PasoBienvenida(icono: "map.fill", titulo: "Encontrá partidos cerca", texto: "En el Mapa ves los partidos a los que les falta gente. Tocá uno y pedí tu lugar en el puesto que juegues."),
        PasoBienvenida(icono: "plus.circle.fill", titulo: "¿Te falta uno? Publicalo", texto: "En Crear armás tu partido con los puestos que buscás. Te llegan los pedidos y elegís a quién sumar."),
        PasoBienvenida(icono: Icono.trofeo, titulo: "Torneos, ranking y amigos", texto: "Armá ligas con tus amigos, sumá partidos en el ranking y cumplí: bajarte a último momento baja tu reputación.")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer()
            Icono(nombre: pasos[paso].icono, tamano: 56.0, color: Tema.lima)
            Text(pasos[paso].titulo).font(Tema.titular(34))
            Text(pasos[paso].texto).foregroundStyle(Tema.tenue)
            Spacer()
            // Puntitos del paso.
            HStack(spacing: 8) {
                ForEach(0..<pasos.count, id: \.self) { i in
                    Circle().fill(i == paso ? Tema.lima : Tema.panel).frame(width: 8, height: 8)
                }
            }
            BotonPrincipal(texto: paso < pasos.count - 1 ? "Siguiente" : "Empezar") {
                if paso < pasos.count - 1 { paso += 1 } else { cerrar() }
            }
            if paso < pasos.count - 1 {
                BotonSecundario(texto: "Saltear") { cerrar() }
            }
        }
        .foregroundStyle(Color.white)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }
}
