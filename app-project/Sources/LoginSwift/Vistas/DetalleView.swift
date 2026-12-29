import SwiftUI

// Detalle de un partido.
struct DetalleView: View {
    let partidoId: String
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    // openURL abre enlaces y otras apps.
    @Environment(\.openURL) var openURL
    // true muestra la confirmación.
    @State private var confirmar: Bool = false
    // Jugador que el organizador quiere sacar, mientras se confirma.
    @State private var sacando: Persona? = nil
    @State private var editando: Bool = false
    // Confirmación para armar el mismo partido otra semana.
    @State private var repitiendo: Bool = false
    // Cartel "¡Estás adentro!" al quedar anotado en el partido.
    @State private var festejo: Bool = false

    var body: some View {
        // ScrollViewReader deja mover la pantalla hasta una parte (lo usa el recorrido de las publicidades).
        ScrollViewReader { lector in
            ScrollView {
                // Puede haber desaparecido mientras se miraba.
                if let partido = tienda.partido(partidoId) {
                    contenido(partido)
                } else {
                    Vacio(titulo: "Este partido ya no existe", detalle: "El organizador lo canceló.")
                }
            }
            #if DEBUG && !SKIP
            .task { await bajarEnDemo(lector) }
            #endif
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Partido")
        .tituloChico()
        .task {
            // Nombres de los que juegan y, si ya se jugó, las faltas marcadas.
            guard let partido = tienda.partido(partidoId) else { return }
            // Sin cuenta no se leen los perfiles de nadie.
            if !tienda.esVisitante { tienda.traerJugadoresDe(partido) }
            tienda.marcarVisto(partidoId)
            if tienda.puedoMarcarFaltas(partido) { await tienda.cargarFaltasDe(partidoId) }
            await tienda.cargarClima(partido)
            await tienda.cargarFotos(partido)
        }
        .sheet(isPresented: $editando) {
            if let partido = tienda.partido(partidoId) { EditarPartidoView(partido: partido) }
        }
        // Cuando paso a estar anotado (me aceptaron o me sumé), festeja un momento.
        .onChange(of: tienda.partido(partidoId)?.aceptados[tienda.perfil.id] ?? "") { antes, ahora in
            guard antes.isEmpty, !ahora.isEmpty else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { festejo = true }
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 2_200_000_000)
                withAnimation(.easeOut(duration: 0.3)) { festejo = false }
            }
        }
        .overlay(alignment: .top) {
            if festejo {
                HStack(spacing: 10) {
                    Icono(nombre: "checkmark.circle.fill", tamano: 22.0, color: Tema.barra)
                    Text("¡Estás adentro!").font(.headline).foregroundStyle(Tema.barra)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Tema.lima)
                .clipShape(Capsule())
                .padding(.top, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    // Todo el contenido de la pantalla.
    #if DEBUG && !SKIP
    /// En el recorrido de las publicidades, baja solo hasta el refuerzo o la calificación.
    private func bajarEnDemo(_ lector: ScrollViewProxy) async {
        let argumentos = ProcessInfo.processInfo.arguments
        if argumentos.contains("-demoRevancha") {
            // Baja despacio hasta el resultado y el botón de la revancha (o, en el nuevo, hasta "Desafiar").
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            withAnimation(.easeInOut(duration: 1.6)) { lector.scrollTo(partidoId == "rv1" ? "demo-resultado" : "demo-desafio", anchor: .center) }
            if partidoId == "rv1" {
                try? await Task.sleep(nanoseconds: 2_200_000_000)
                withAnimation(.easeInOut(duration: 1.2)) { lector.scrollTo("demo-revancha", anchor: .bottom) }
            }
            return
        }
        if argumentos.contains("-demoNovedades") {
            // Baja hasta las fotos del partido (el de ayer).
            guard partidoId == "rv1" else { return }
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation(.easeInOut(duration: 1.4)) { lector.scrollTo("demo-fotos", anchor: .center) }
            return
        }
        if argumentos.contains("-demoFalta1") {
            // Primera vez: baja hasta "Pedir refuerzo". Con el equipo completo, se queda arriba.
            guard let partido = tienda.partido(partidoId), tienda.lugaresLibres(partido) > 0 else { return }
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation(.easeInOut(duration: 1.4)) { lector.scrollTo("demo-refuerzo", anchor: .center) }
            return
        }
        guard argumentos.contains("-demoGuion"), let partido = tienda.partido(partidoId) else { return }
        try? await Task.sleep(nanoseconds: 1_300_000_000)
        withAnimation(.easeInOut(duration: 1.2)) {
            lector.scrollTo(partido.pagoJugador > 0 ? "demo-refuerzo" : "demo-calificar", anchor: .center)
        }
    }
    #endif

    private func contenido(_ partido: Partido) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Mapa fijo con el punto del partido.
            MapaView(
                puntos: [PuntoMapa(id: partido.id, lugar: partido.lugar, texto: Fechas.hora(partido.fecha), destacado: true)],
                centro: partido.lugar, km: 1.5, interactivo: false
            )
            .frame(height: 230)
            VStack(alignment: .leading, spacing: 14) {
                Text(estado(partido)).font(.headline).foregroundStyle(Tema.lima)
                HStack(alignment: .top) {
                    Text(partido.direccion).font(Tema.titular(36))
                    Spacer()
                    // Guardar la cancha: sus partidos salen primero al buscar.
                    Button { tienda.cambiarFavorita(partido) } label: {
                        Icono(nombre: tienda.esFavorita(partido) ? "star.fill" : "star", tamano: 24.0, color: tienda.esFavorita(partido) ? Tema.dorado : Tema.tenue)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tienda.esFavorita(partido) ? "Sacar de mis canchas" : "Guardar en mis canchas")
                }
                if partido.esVs { versus(partido) }
                // ¿Venís? y lugar guardado por un amigo.
                ConfirmarView(partido: partido) { confirmar = true }
                LlegaronView(partido: partido) { abrir(.chat(partido.id)) }
                LugarGuardadoView(partido: partido)
                EsperaView(partido: partido)
                SumarseSinCuentaView(partido: partido)
                VStack(spacing: 0) {
                    dato("Cuándo", "\(Fechas.dia(partido.fecha)), \(Fechas.hora(partido.fecha))")
                    if !partido.zona.isEmpty { dato("Zona", partido.zona) }
                    dato("Formato", partido.formato.nombre)
                    dato("Nivel", partido.nivel.nombre)
                    if partido.tipo != .abierto { dato("Juegan", partido.tipo.nombre) }
                    if partido.fijo { dato("Se repite", partido.textoFijo) }
                    dato("Organiza", tienda.esMio(partido) ? "Vos" : partido.organizadorNombre)
                    if partido.gratis { dato("Precio", "Gratis, nadie paga") }
                    if partido.precio > 0 { dato("Precio", "$\(partido.precio) cada uno") }
                    if partido.pagoJugador > 0 { dato("Refuerzo", "$\(partido.pagoJugador) al que venga a completar") }
                }
                // Pronóstico para la hora del partido.
                if let clima = tienda.climas[partido.id] {
                    HStack(spacing: 12) {
                        Icono(nombre: clima.icono, tamano: 24.0, color: Tema.lima)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(clima.grados) · \(clima.lluvia)% de lluvia").fontWeight(.semibold)
                            Text(clima.sol).font(.footnote).foregroundStyle(Tema.tenue)
                            // Con lluvia probable, quien organiza consulta en el chat.
                            if clima.lluvia >= 60 && tienda.esMio(partido) && !partido.cancelado && partido.fecha > Date() {
                                Button(tienda.yaRecordado(partido.id, "lluvia") ? "Ya preguntaste en el chat" : "¿Se juega igual? Preguntar en el chat") {
                                    tienda.preguntarPorLluvia(partido, lluvia: clima.lluvia)
                                }
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundStyle(Tema.lima)
                                .disabled(tienda.yaRecordado(partido.id, "lluvia"))
                                .padding(.top, 4)
                            }
                        }
                        Spacer()
                    }
                    .padding(12)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                if !partido.nota.isEmpty {
                    Text(partido.nota).padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Tema.panel).clipShape(RoundedRectangle(cornerRadius: 10))
                }
                PagoView(partido: partido)
                DeudoresView(partido: partido)
                // Alquilar jugador: quien organiza ofrece plata en las últimas 24 h; el jugador lo ve en naranja.
                AlquilerView(partido: partido).id("demo-refuerzo")
                // Quien organiza: pedir ayuda a los de la zona y los que se anotaron por el link.
                AlbumPartidoView(partido: partido).id("demo-fotos")
                BuscarJugadoresBoton(partido: partido)
                UrgenteView(partido: partido)
                AnotadosWebView(partido: partido)
                if !tienda.esVisitante {
                    MenuModeracion(usuarioId: partido.organizadorId, nombre: partido.organizadorNombre, contexto: "partido:\(partido.id)", etiqueta: "Agregar de amigo, reportar o bloquear")
                }
                // Abre la app de mapas preferida.
                BotonPrincipal(texto: "Cómo llegar") { navegar(partido, con: tienda.perfil.appMapas) }
                // Menú para usar otra.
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
                if !tienda.esVisitante { juegan(partido) }
                // Sin cuenta no se ven los nombres ni lo que pasó adentro del partido.
                if !tienda.esVisitante {
                    ReservadosView(partido: partido)
                    EquiposView(partido: partido)
                    FiguraView(partido: partido)
                    CalificarCompanerosView(partido: partido).id("demo-calificar")
                    ResultadoPartidoView(partido: partido).id("demo-resultado")
                    DesafioView(partido: partido, abrir: abrir).id("demo-desafio")
                }
                // Mandarlo por WhatsApp para completarlo.
                if !partido.cancelado && partido.fecha > Date() {
                    ShareLink(item: tienda.textoParaCompartir(partido)) {
                        Label("Compartir partido", systemImage: "square.and.arrow.up")
                            .fontWeight(.semibold)
                            .foregroundStyle(Tema.lima)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                    }
                }
                // Agendarlo, si todavía no se jugó.
                if !partido.cancelado && partido.fecha > Date() && !tienda.esVisitante {
                    CalendarioBoton(partido: partido)
                }
                // El mismo partido otra semana, con lugar guardado para los que jugaron. El fijo lo hace solo.
                if tienda.esMio(partido) && !partido.fijo && !tienda.esVisitante {
                    Button {
                        repitiendo = true
                    } label: {
                        Label(partido.esVs ? "Armar la revancha" : "Repetir otra semana", systemImage: "arrow.clockwise.circle")
                            .fontWeight(.semibold)
                            .foregroundStyle(Tema.lima)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                    }
                    .id("demo-revancha")
                }
                // Si se canceló, no hay nada para hacer. Sin cuenta, tampoco.
                if !partido.cancelado && !tienda.esVisitante { acciones(partido) }
            }
            .padding(20)
        }
        .foregroundStyle(Color.white)
        // Confirmación para cancelar o bajarse.
        .confirmationDialog(
            sacando.map { "¿Sacar a \($0.nombre)?" } ?? "",
            isPresented: Binding(get: { sacando != nil }, set: { if !$0 { sacando = nil } }), titleVisibility: .visible
        ) {
            Button("Sacar del partido", role: .destructive) {
                if let persona = sacando { tienda.sacar(partidoId, jugadorId: persona.id) }
                sacando = nil
            }
            Button("Volver", role: .cancel) { sacando = nil }
        } message: {
            Text("Su lugar vuelve a quedar libre. Hasta \(Int(Partido.horasSacar)) horas antes podés hacerlo.")
        }
        .confirmationDialog(
            tienda.esMio(partido) ? "¿Cancelar este partido?" : "¿Bajarte de este partido?",
            isPresented: $confirmar, titleVisibility: .visible
        ) {
            Button(tienda.esMio(partido) ? (partido.fijo ? "Cancelar solo esta semana" : "Cancelar partido") : "Bajarme", role: .destructive) {
                if tienda.esMio(partido) {
                    // Cierra la pantalla y cancela.
                    dismiss()
                    tienda.cancelar(partidoId)
                } else {
                    tienda.bajarme(partidoId)
                }
            }
            // Partido fijo: también se puede cortar para que no se arme más.
            if tienda.esMio(partido) && partido.fijo {
                Button("Cancelar y no repetir más", role: .destructive) {
                    dismiss()
                    tienda.cancelar(partidoId, cortarFijo: true)
                }
            }
            // cancel solo cierra el cartel.
            Button("Volver", role: .cancel) { }
        } message: {
            if !tienda.esMio(partido), case .conFalta(let tipo) = tienda.baja(partido) {
                Text("Falta poco para el partido: si te bajás, tu reputación baja \(tipo.puntos * 3) puntos. Cuanto antes avises, menos descuenta.")
            } else if tienda.esMio(partido) && partido.fijo {
                Text("Es un partido fijo: si cancelás solo este, el siguiente se arma igual.")
            }
        }
        .confirmationDialog("¿Armar el mismo partido el \(Fechas.dia(tienda.proximaSemana(partido)))?", isPresented: $repitiendo, titleVisibility: .visible) {
            Button("Armarlo") {
                if let nuevo = tienda.repetir(partidoId) { abrir(.detalle(nuevo)) }
            }
            Button("Volver", role: .cancel) { }
        } message: {
            Text(tienda.partido(partidoId)?.esVs == true
                 ? "Misma cancha, hora y equipo, con lugar guardado para los que jugaron. Después tocá \"Desafiar a otro partido\" y elegí el del rival cuando lo arme."
                 : "Misma cancha, hora y puestos. Los que jugaron quedan con su lugar guardado hasta que confirman, y les avisamos.")
        }
    }

    // Quiénes ya están confirmados. El organizador puede sacarlos antes, o marcar quién no fue después.
    @ViewBuilder private func juegan(_ partido: Partido) -> some View {
        let jugadores = tienda.jugadoresDe(partido)
        if !jugadores.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Juegan (\(jugadores.count))").font(.headline)
                if tienda.puedoMarcarFaltas(partido) {
                    Text("Tocá a quien no fue: baja su reputación.").font(.footnote).foregroundStyle(Tema.tenue)
                }
                ForEach(jugadores) { persona in
                    HStack(spacing: 10) {
                        // La foto abre su perfil (menos la mía y la de los anotados sin cuenta).
                        if persona.id != tienda.perfil.id && Fotos.tieneCuenta(persona.id) {
                            Button { tienda.verJugador(persona.id, nombre: persona.nombre) } label: {
                                Avatar(uid: persona.id, nombre: persona.nombre, tamano: 38.0, borde: Tema.linea)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Ver perfil de \(persona.nombre)")
                        } else {
                            Avatar(uid: persona.id, nombre: persona.nombre, tamano: 38.0, version: persona.id == tienda.perfil.id ? tienda.versionFoto : 0.0, borde: Tema.linea)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(persona.nombre)
                                // Confirmó que va ("¿Venís?").
                                if partido.llegaron[persona.id] == true {
                                    Image(systemName: "location.fill").font(.footnote).foregroundStyle(Tema.lima).accessibilityLabel("Llegó a la cancha")
                                } else if partido.confirmados[persona.id] == true {
                                    Image(systemName: "checkmark.circle.fill").font(.footnote).foregroundStyle(Tema.lima).accessibilityLabel("Confirmó")
                                }
                            }
                            Text(tienda.puestoEn(partido, persona.id)?.nombre ?? "").font(.footnote).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        // Quien organiza marca quién ya pagó; los demás solo lo ven.
                        if partido.precio > 0 && persona.id != partido.organizadorId {
                            let pago = partido.pagaron[persona.id] == true
                            if tienda.esMio(partido) && !partido.cancelado {
                                Button {
                                    tienda.alternarPago(partido.id, persona.id)
                                } label: {
                                    Text(pago ? "Pagó" : "Debe").font(.footnote).fontWeight(.semibold).foregroundStyle(pago ? Tema.lima : Tema.tenue).frame(minWidth: 44, minHeight: 40)
                                }
                                .buttonStyle(.plain)
                            } else if pago {
                                Text("Pagó").font(.footnote).foregroundStyle(Tema.lima)
                            }
                        }
                        // A quien organiza no se lo saca ni se le marca falta.
                        if persona.id == partido.organizadorId {
                            EmptyView()
                        } else if tienda.puedoMarcarFaltas(partido) {
                            let falto = tienda.noVino(partido.id, persona.id)
                            Button {
                                tienda.alternarNoVino(partido.id, persona.id)
                            } label: {
                                Text(falto ? "No vino" : "Vino").fontWeight(.semibold).foregroundStyle(falto ? Tema.aviso : Tema.lima).frame(minHeight: 40)
                            }
                            .buttonStyle(.plain)
                        } else if tienda.esMio(partido) && !partido.cancelado && partido.horasParaEmpezar() > Partido.horasSacar {
                            Button {
                                sacando = persona
                            } label: {
                                Text("Sacar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // Partido vs: este equipo contra el otro, con la plantilla del rival.
    @ViewBuilder private func versus(_ partido: Partido) -> some View {
        let rival = tienda.rival(partido)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(partido.equipo).font(.headline).foregroundStyle(Tema.lima)
                Text("vs").font(.subheadline).foregroundStyle(Tema.tenue)
                Text(rival?.equipo ?? "Equipo rival").font(.headline)
            }
            if rival != nil && !tienda.vsConfirmado(partido) {
                Text("Esperando que el otro organizador acepte el desafío.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            if let rival {
                let jugadores = tienda.jugadoresDe(rival)
                Text(jugadores.isEmpty ? "Todavía no se sumó nadie al rival." : jugadores.map { $0.nombre }.joined(separator: ", "))
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                let faltan = tienda.lugaresLibres(rival)
                Button {
                    abrir(.detalle(rival.id))
                } label: {
                    Text(faltan > 0 ? "Ver \(rival.equipo): faltan \(faltan)" : "Ver \(rival.equipo)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Tema.lima)
                        .frame(minHeight: 40)
                }
                .buttonStyle(.plain)
                .task { if !tienda.esVisitante { tienda.traerJugadoresDe(rival) } }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    // Estado del partido, visto por mí.
    private func estado(_ partido: Partido) -> String {
        if partido.cancelado { return "Se canceló" }
        if tienda.esMio(partido) { return "Lo organizás vos" }
        guard let solicitud = tienda.miSolicitud(partidoId) else { return tienda.titulo(partido) }
        switch solicitud.estado {
        case .aceptada: return "Confirmado"
        case .pendiente: return tienda.esSuplente(solicitud) ? "En lista de espera" : "Esperando al organizador"
        case .rechazada: return "El organizador no aceptó tu pedido"
        }
    }

    // Renglón con un dato y su valor.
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

    // Arma el enlace y lo abre.
    private func navegar(_ partido: Partido, con app: AppMapas) {
        if let url = app.enlace(a: partido.lugar) { openURL(url) }
    }

    // Puestos que se buscan.
    private func lugares(_ partido: Partido) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Lugares").font(.headline)
            // \.posicion: usa el puesto para distinguir cada renglón.
            ForEach(partido.cupos, id: \.posicion) { cupo in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 8) {
                            Text(cupo.posicion.nombre)
                            // Señala el puesto que juego en este formato.
                            if tienda.perfil.puesto(partido.formato) == cupo.posicion {
                                Text("Tu puesto").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima)
                            }
                        }
                        Text(textoLibres(tienda.libres(partido, cupo.posicion), de: cupo.cantidad))
                            .font(.footnote)
                            .foregroundStyle(Tema.tenue)
                    }
                    Spacer()
                    // "Unirme" aparece solo si puedo pedirlo.
                    if puedePedir(partido, cupo.posicion) {
                        Button {
                            tienda.pedirLugar(partidoId, posicion: cupo.posicion)
                        } label: {
                            // Lleno: queda de suplente, por si alguien se baja.
                            Text(tienda.libres(partido, cupo.posicion) > 0 ? "Unirme" : "Suplente")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(Tema.barra)
                                .padding(.horizontal, 18)
                                .frame(height: 44)
                                .background(Tema.lima)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(tienda.libres(partido, cupo.posicion) > 0 ? "Unirme como \(cupo.posicion.nombre.lowercased())" : "Anotarme de suplente como \(cupo.posicion.nombre.lowercased())")
                        // Alquiler: ir a completar cobrando lo que ofrece quien organiza.
                        if partido.pagoJugador > 0 && tienda.libres(partido, cupo.posicion) > 0 {
                            Button {
                                tienda.pedirLugar(partidoId, posicion: cupo.posicion, alquilado: true)
                            } label: {
                                Text("Refuerzo")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Tema.barra)
                                    .padding(.horizontal, 14)
                                    .frame(height: 44)
                                    .background(AlquilerView.naranja)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Ir como refuerzo de \(cupo.posicion.nombre.lowercased()), te pagan $\(partido.pagoJugador)")
                        }
                    }
                }
                .frame(minHeight: 48)
            }
        }
    }

    // Todas las condiciones para pedir un lugar.
    private func puedePedir(_ partido: Partido, _ posicion: Posicion) -> Bool {
        !tienda.esVisitante && !partido.cancelado && !tienda.esMio(partido) && tienda.miSolicitud(partidoId) == nil && partido.fecha > Date()
            && partido.aceptados[tienda.perfil.id] == nil && tienda.lugarParaMi(partido) == nil
    }

    // Cuántos lugares quedan.
    private func textoLibres(_ libres: Int, de total: Int) -> String {
        libres == 0 ? "Completo" : "\(libres) de \(total) sin cubrir"
    }

    // Botones de abajo, según sea organizador o jugador.
    @ViewBuilder private func acciones(_ partido: Partido) -> some View {
        VStack(spacing: 10) {
            if tienda.esMio(partido) { PedidosView(partidoId: partidoId, abrir: abrir) }
            if tienda.puedeChatear(partido) {
                BotonSecundario(texto: "Abrir chat") { abrir(.chat(partidoId)) }
            }
            if tienda.esMio(partido) {
                if partido.fecha > Date() { BotonSecundario(texto: "Editar partido") { editando = true } }
                BotonSecundario(texto: "Cancelar partido", color: Tema.aviso) { confirmar = true }
            } else if let solicitud = tienda.miSolicitud(partidoId), solicitud.estado != .rechazada, partido.fecha > Date() {
                if tienda.baja(partido) == .cerrada {
                    Text("Falta menos de \(Int(Partido.horasCierre)) horas: ya no te podés bajar. Si no podés ir, avisá por el chat.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                } else {
                    BotonSecundario(texto: solicitud.estado == .aceptada ? "Bajarme del partido" : "Retirar pedido", color: Tema.aviso) { confirmar = true }
                }
            }
        }
    }
}

/// El organizador corrige su partido. Los puestos con aceptados no pueden quedar con menos lugares.
struct EditarPartidoView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @State private var fecha: Date = Date()
    @State private var direccion: String = ""
    @State private var cantidades: [Posicion: Int] = [:]
    @State private var precio: String = ""
    @State private var nota: String = ""
    @State private var nivel: Nivel = .intermedio
    @State private var tipo: TipoPartido = .abierto
    @State private var alias: String = ""
    @State private var modoPago: Int = 0
    @State private var esperaAutomatica: Bool = false
    @State private var fijo: Bool = false
    @State private var cadaDias: Int = 7
    @State private var vecesFijo: Int = 0
    @State private var cargado: Bool = false

    // Aceptados por puesto: el mínimo de cada contador.
    private func ocupados(_ posicion: Posicion) -> Int {
        partido.aceptados.values.filter { $0 == posicion.rawValue }.count
    }

    private var pendiente: String? {
        if direccion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Falta el nombre de la cancha." }
        if fecha <= Date() { return "La fecha tiene que ser futura." }
        if Moderacion.ofensivo(direccion + " " + nota) { return Moderacion.aviso }
        if modoPago == 1 && precio.isEmpty { return "Poné cuánto paga cada uno." }
        if modoPago == 1 && Int(precio) == nil { return "El precio va en números, sin puntos." }
        if partido.formato.posiciones.reduce(0, { $0 + (cantidades[$1] ?? 0) }) == 0 { return "Tiene que quedar al menos un lugar." }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Editar partido").font(Tema.titular(32))
                TextField("Nombre de la cancha", text: $direccion, prompt: Text("Nombre de la cancha").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                DatePicker("Fecha y hora", selection: $fecha, displayedComponents: [.date, .hourAndMinute])
                Text("Lugares").font(.headline)
                ForEach(partido.formato.posiciones) { posicion in
                    let cantidad = cantidades[posicion] ?? 0
                    let minimo = ocupados(posicion)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(posicion.nombre)
                            if minimo > 0 { Text("\(minimo) ya aceptado\(minimo == 1 ? "" : "s")").font(.footnote).foregroundStyle(Tema.tenue) }
                        }
                        Spacer()
                        Stepper("\(cantidad)", onIncrement: { cantidades[posicion] = min(partido.formato.jugadores - 1, cantidad + 1) }, onDecrement: { cantidades[posicion] = max(minimo, cantidad - 1) })
                            .fixedSize()
                    }
                }
                CampoPago(modo: $modoPago, precio: $precio, alias: $alias)
                TextField("Nota", text: $nota, prompt: Text("Nota para los que juegan").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                Text("Nivel").font(.headline)
                HStack(spacing: 8) {
                    ForEach(Nivel.allCases) { opcion in
                        ChipOpcion(texto: opcion.nombre, elegido: nivel == opcion) { nivel = opcion }
                    }
                }
                Text("¿Quiénes juegan?").font(.headline)
                HStack(spacing: 8) {
                    ForEach(TipoPartido.allCases) { opcion in
                        ChipOpcion(texto: opcion.nombre, elegido: tipo == opcion) { tipo = opcion }
                    }
                }
                Toggle("Lista de espera automática", isOn: $esperaAutomatica).tint(Tema.lima)
                if !partido.esVs {
                    Toggle("Partido fijo: se repite solo", isOn: $fijo).tint(Tema.lima)
                    if fijo { RepeticionFijo(cadaDias: $cadaDias, veces: $vecesFijo) }
                    if partido.fijo && !fijo {
                        Text("Este es el último: la semana que viene no se arma solo.").font(.footnote).foregroundStyle(Tema.tenue)
                    }
                }
                if let pendiente {
                    Text(pendiente).font(.footnote).foregroundStyle(Tema.tenue)
                }
                BotonPrincipal(texto: "Guardar cambios", activo: pendiente == nil && !tienda.sinConexion) {
                    let cupos = partido.formato.posiciones.map { Cupo(posicion: $0, cantidad: cantidades[$0] ?? 0) }
                    if tienda.editar(partido.id, fecha: fecha, direccion: direccion, cupos: cupos, precio: modoPago == 1 ? (Int(precio) ?? 0) : 0, nota: nota, nivel: nivel, tipo: tipo, alias: modoPago == 1 ? alias : "", gratis: modoPago == 2, esperaAutomatica: esperaAutomatica, fijo: fijo, cadaDias: cadaDias, vecesFijo: vecesFijo) {
                        dismiss()
                    }
                }
                BotonSecundario(texto: "Volver") { dismiss() }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .onAppear {
            // Arranca con los datos actuales, una sola vez.
            guard !cargado else { return }
            cargado = true
            fecha = partido.fecha
            direccion = partido.direccion
            precio = partido.precio > 0 ? "\(partido.precio)" : ""
            nota = partido.nota
            nivel = partido.nivel
            tipo = partido.tipo
            alias = partido.alias
            modoPago = partido.gratis ? 2 : (partido.precio > 0 ? 1 : 0)
            esperaAutomatica = partido.esperaAutomatica
            fijo = partido.fijo
            cadaDias = partido.cadaDias
            vecesFijo = partido.vecesFijo
            for cupo in partido.cupos { cantidades[cupo.posicion] = cupo.cantidad }
        }
    }
}
