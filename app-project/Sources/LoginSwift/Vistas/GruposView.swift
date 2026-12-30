import SwiftUI

/// Mis grupos fijos: los de siempre, con su chat y sus partidos.
struct GruposView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @State private var nombre: String = ""
    @State private var elegidos: [String: Bool] = [:]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Grupos").font(Tema.titular(36))
                Text("Los de siempre: un chat para todos, y partidos que solo ven ustedes.").foregroundStyle(Tema.tenue)
                NavigationLink { RankingGruposView() } label: {
                    HStack {
                        Icono(nombre: Icono.trofeo, tamano: 20.0, color: Tema.lima)
                        Text("Ranking de grupos").fontWeight(.semibold)
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
                    }
                    .padding(14)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                ForEach(tienda.gruposInvitado, id: \.id) { grupo in
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Te invitaron a \(grupo.nombre)").font(.headline)
                        Text("Lo armó \(grupo.miembros[grupo.duenoId] ?? "un amigo"). Si entrás, ves su chat y sus partidos.")
                            .font(.footnote).foregroundStyle(Tema.tenue)
                        HStack(spacing: 10) {
                            BotonPrincipal(texto: "Entrar") { tienda.responderGrupo(grupo.id, acepto: true) }
                            BotonSecundario(texto: "No, gracias", color: Tema.tenue) { tienda.responderGrupo(grupo.id, acepto: false) }
                        }
                    }
                    .padding(14)
                    .background(Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                ForEach(tienda.grupos, id: \.id) { grupo in
                    Button {
                        abrir(.grupo(grupo.id))
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(grupo.nombre).font(.headline)
                                Text("\(grupo.miembros.count) integrantes").font(.footnote).foregroundStyle(Tema.tenue)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
                        }
                        .foregroundStyle(Color.white)
                        .padding(14)
                        .background(Tema.panel)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .tocableEntero()
                    }
                    .buttonStyle(.plain)
                }
                nuevo
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Grupos")
        .tituloChico()
    }

    @ViewBuilder private var nuevo: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Nuevo grupo").font(.headline)
            TextField("Nombre", text: $nombre, prompt: Text("Nombre: \"Los del martes\"").foregroundStyle(Tema.tenue))
                .textFieldStyle(.plain)
                .enCampo()
            if tienda.amigos.isEmpty {
                Text("Primero agregá amigos: el grupo se arma con ellos.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            ForEach(tienda.amigos) { amigo in
                Toggle(amigo.nombre, isOn: Binding(get: { elegidos[amigo.id] == true }, set: { elegidos[amigo.id] = $0 }))
                    .tint(Tema.lima)
            }
            Text("Los que elijas reciben una invitación y entran si aceptan.").font(.footnote).foregroundStyle(Tema.tenue)
            BotonPrincipal(texto: "Crear grupo", activo: !nombre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !tienda.sinConexion) {
                let amigos = tienda.amigos.filter { elegidos[$0.id] == true }
                if let id = tienda.crearGrupo(nombre, con: amigos) {
                    nombre = ""
                    elegidos = [:]
                    abrir(.grupo(id))
                }
            }
        }
    }
}

/// Un grupo: chat, partidos e integrantes.
struct GrupoView: View {
    let grupoId: String
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    @State private var confirmar: Bool = false
    @State private var nuevaEncuesta: Bool = false

    var body: some View {
        ScrollView {
            if let grupo = tienda.grupo(grupoId) {
                VStack(alignment: .leading, spacing: 18) {
                    Text(grupo.nombre).font(Tema.titular(32))
                    BotonPrincipal(texto: "Abrir el chat") { abrir(.chatGrupo(grupo.id)) }
                    let partidos = tienda.partidosDe(grupo.id)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Partidos").font(.headline)
                        if partidos.isEmpty {
                            Text("Ninguno por ahora. Al crear un partido, elegí este grupo en \"¿Para quién?\".").font(.footnote).foregroundStyle(Tema.tenue)
                        }
                        ForEach(partidos) { partido in
                            Button {
                                abrir(.detalle(partido.id))
                            } label: {
                                FilaPartido(partido: partido, titulo: partido.direccion, estado: tienda.titulo(partido))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if tienda.esDueno(grupo) { InvitarPorLink(grupo: grupo) }
                    encuestas(grupo)
                    historial(grupo)
                    integrantes(grupo)
                    BotonSecundario(texto: tienda.esDueno(grupo) ? "Borrar el grupo" : "Salir del grupo", color: Tema.aviso) { confirmar = true }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(Color.white)
                .padding(20)
            } else {
                Vacio(titulo: "Ya no estás en este grupo", detalle: "Lo borraron o saliste.")
                    .padding(20)
            }
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .task { await tienda.cargarResultadosDelGrupo(grupoId) }
        .onAppear { tienda.seguirEncuestas(grupoId) }
        .onDisappear { tienda.dejarEncuestas(grupoId) }
        .sheet(isPresented: $nuevaEncuesta) { NuevaEncuestaView(grupoId: grupoId) }
        .navigationTitle(tienda.grupo(grupoId)?.nombre ?? "Grupo")
        .tituloChico()
        .confirmationDialog(tienda.grupo(grupoId).map { tienda.esDueno($0) } == true ? "¿Borrar el grupo para todos?" : "¿Salir del grupo?", isPresented: $confirmar, titleVisibility: .visible) {
            Button(tienda.grupo(grupoId).map { tienda.esDueno($0) } == true ? "Borrar" : "Salir", role: .destructive) {
                tienda.dejarGrupo(grupoId)
                cerrar()
            }
            Button("Cancelar", role: .cancel) {}
        }
    }

    /// Encuestas de la semana: tocás una opción para votar (y la podés cambiar).
    @ViewBuilder private func encuestas(_ grupo: Grupo) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Encuestas").font(.headline)
                Spacer()
                Button("Nueva") { nuevaEncuesta = true }.foregroundStyle(Tema.lima)
            }
            let lista = tienda.encuestas(grupo.id)
            if lista.isEmpty {
                Text("Preguntale algo al grupo (\"¿Pizza después?\") o armá una votación de día y hora para el próximo partido.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            ForEach(lista) { encuesta in
                TarjetaEncuesta(encuesta: encuesta)
            }
        }
    }

    /// Goleadores del grupo y cómo salieron los últimos partidos.
    @ViewBuilder private func historial(_ grupo: Grupo) -> some View {
        let jugados = tienda.jugadosDe(grupo.id).filter { tienda.resultados[$0.id] != nil }
        let tabla = tienda.goleadores(grupo.id)
        if !tabla.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Goleadores").font(.headline)
                ForEach(Array(tabla.prefix(5).enumerated()), id: \.offset) { indice, fila in
                    HStack {
                        Text("\(indice + 1). \(fila.nombre)").fontWeight(indice == 0 ? .bold : .regular)
                        Spacer()
                        Text("\(fila.goles)").fontWeight(.bold).foregroundStyle(Tema.lima)
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(12)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        if !jugados.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Últimos resultados").font(.headline)
                ForEach(jugados.prefix(5)) { partido in
                    if let r = tienda.resultados[partido.id]?.resultado {
                        HStack {
                            Text(Fechas.dia(partido.fecha)).foregroundStyle(Tema.tenue)
                            Spacer()
                            // En un vs: nuestro equipo contra el rival; si no, Claros contra Oscuros.
                            let rival = partido.esVs ? (tienda.partido(partido.vsId)?.equipo ?? "Rival") : EquiposParejos.nombres[1]
                            let nuestro = partido.esVs ? (partido.equipo.isEmpty ? grupo.nombre : partido.equipo) : EquiposParejos.nombres[0]
                            Text("\(nuestro) \(r.golesA) - \(r.golesB) \(rival)").fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .font(.subheadline)
                    }
                }
            }
        }
    }

    @ViewBuilder private func integrantes(_ grupo: Grupo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Integrantes (\(grupo.miembros.count))").font(.headline)
            ForEach(grupo.personas) { persona in
                HStack {
                    Text(persona.id == tienda.perfil.id ? "Vos" : persona.nombre)
                    if persona.id == grupo.duenoId {
                        Text("· lo creó").font(.footnote).foregroundStyle(Tema.tenue)
                    }
                    Spacer()
                    if tienda.esDueno(grupo) && persona.id != tienda.perfil.id {
                        Button {
                            tienda.alternarEnGrupo(grupo.id, persona)
                        } label: {
                            Text("Sacar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            ForEach(grupo.invitados.map { Persona(id: $0.key, nombre: $0.value) }.sorted { $0.nombre < $1.nombre }) { persona in
                HStack {
                    Text(persona.nombre).foregroundStyle(Tema.tenue)
                    Text("· invitado").font(.footnote).foregroundStyle(Tema.tenue)
                    Spacer()
                    if tienda.esDueno(grupo) {
                        Button {
                            tienda.alternarEnGrupo(grupo.id, persona)
                        } label: {
                            Text("Quitar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if tienda.esDueno(grupo) {
                let afuera = tienda.amigos.filter { grupo.miembros[$0.id] == nil && grupo.invitados[$0.id] == nil }
                if !afuera.isEmpty {
                    Text("Invitar amigos").font(.subheadline).foregroundStyle(Tema.tenue)
                    ForEach(afuera) { amigo in
                        HStack {
                            Text(amigo.nombre)
                            Spacer()
                            Button {
                                tienda.alternarEnGrupo(grupo.id, amigo)
                            } label: {
                                Text("Invitar").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 40)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

/// Mis números: partidos jugados, organizados, puesto favorito y votos de figura.
struct EstadisticasView: View {
    @Environment(Tienda.self) var tienda

    var body: some View {
        let e = tienda.estadisticas
        HStack(spacing: 8) {
            dato("\(e.jugados)", "jugados")
            dato("\(e.organizados)", "organizados")
            dato("\(e.votosFigura)", "veces figura")
        }
        .task { await tienda.cargarEstadisticas() }
        if let puesto = e.puestoFavorito {
            Text("Donde más jugaste: \(puesto.nombre.lowercased())").font(.footnote).foregroundStyle(Tema.tenue)
        }
    }

    private func dato(_ numero: String, _ texto: String) -> some View {
        VStack(spacing: 2) {
            Text(numero).font(Tema.titular(26)).foregroundStyle(Tema.lima)
            Text(texto).font(.caption).foregroundStyle(Tema.tenue)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// Una fila del historial: cancha, fecha, resultado y si está validado.
struct FilaHistorial: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        let cargado = tienda.resultados[partido.id]
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(partido.direccion).font(.headline)
                Text("\(Fechas.dia(partido.fecha)) · \(partido.formato.nombre) · \(tienda.plantel(partido).count) jugadores")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                if let r = cargado?.resultado, let mios = r.goles[tienda.perfil.id] {
                    Text(mios == 1 ? "Hiciste 1 gol" : "Hiciste \(mios) goles").font(.footnote).foregroundStyle(Tema.lima)
                }
            }
            Spacer()
            if let cargado {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(cargado.resultado.golesA) - \(cargado.resultado.golesB)").font(.headline)
                    Text(cargado.validado ? "Validado" : "Sin validar").font(.caption).foregroundStyle(cargado.validado ? Tema.lima : Tema.tenue)
                }
            } else {
                Text("Sin resultado").font(.caption).foregroundStyle(Tema.tenue)
            }
        }
        .foregroundStyle(Color.white)
        .padding(14)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .tocableEntero()
        .task { await tienda.cargarResultado(partido.id) }
    }
}

/// Armar una encuesta para el grupo: la pregunta y de 2 a 4 opciones.
struct NuevaEncuestaView: View {
    let grupoId: String
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var cerrar
    @State private var pregunta: String = ""
    @State private var opciones: [String] = ["Voy", "No puedo", "", ""]
    // 0: encuesta común. 1: votación de día y hora.
    @State private var tipo: Int = 1
    @State private var horarios: [Date] = [NuevaEncuestaView.sugerido(1), NuevaEncuestaView.sugerido(2)]

    /// Un horario de arranque: dentro de unos días, a las 21.
    static func sugerido(_ dias: Int) -> Date {
        let base = Calendar.current.date(byAdding: .day, value: dias, to: Date()) ?? Date()
        return Calendar.current.date(bySettingHour: 21, minute: 0, second: 0, of: base) ?? base
    }

    private var lista: Bool { tipo == 0 ? Encuesta.valida(pregunta: pregunta, opciones: opciones) : Encuesta.horariosValidos(horarios) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Tipo", selection: $tipo) {
                        Text("Día y hora").tag(1)
                        Text("Pregunta").tag(0)
                    }
                    .pickerStyle(.segmented)
                }
                .listRowBackground(Tema.panel)
                if tipo == 1 {
                    Section("Horarios (de 2 a 4)") {
                        ForEach(0..<horarios.count, id: \.self) { i in
                            DatePicker("Opción \(i + 1)", selection: Binding(get: { horarios[i] }, set: { horarios[i] = $0 }))
                        }
                        if horarios.count < 4 {
                            Button("Agregar otro horario") { horarios.append(NuevaEncuestaView.sugerido(horarios.count + 1)) }.foregroundStyle(Tema.lima)
                        }
                        if horarios.count > 2 {
                            Button("Sacar el último", role: .destructive) { horarios.removeLast() }
                        }
                    }
                    .listRowBackground(Tema.panel)
                    Section {
                        Text("Cada uno vota el que mejor le queda. Vos armás el partido con el que tenga más votos.").font(.footnote).foregroundStyle(Tema.tenue)
                    }
                    .listRowBackground(Tema.panel)
                } else {
                Section("Pregunta") {
                    TextField("¿Quién va el jueves?", text: $pregunta)
                }
                .listRowBackground(Tema.panel)
                Section("Opciones (de 2 a 4)") {
                    ForEach(0..<4, id: \.self) { i in
                        TextField("Opción \(i + 1)", text: Binding(get: { opciones[i] }, set: { opciones[i] = String($0.prefix(40)) }))
                    }
                }
                .listRowBackground(Tema.panel)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Tema.fondo)
            .navigationTitle("Nueva encuesta")
            .tituloChico()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { cerrar() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Publicar") {
                        let hecho: Bool = tipo == 1 ? tienda.crearVotacionHorario(horarios, en: grupoId) : tienda.crearEncuesta(pregunta, opciones: opciones, en: grupoId)
                        if hecho { cerrar() }
                    }
                    .disabled(!lista)
                }
            }
        }
    }
}

/// Ranking de grupos: suma cuando un grupo le juega un vs a otro y los dos organizadores cargan el mismo resultado.
struct RankingGruposView: View {
    @Environment(Tienda.self) var tienda
    @State private var cargando: Bool = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Ranking de grupos").font(Tema.titular(32))
                Text("Armá un partido para tu grupo y desafiá al partido de otro grupo. Cuando los dos organizadores cargan el mismo resultado, se suman los puntos: ganarle a uno de más arriba suma más.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                if cargando {
                    Esqueleto(filas: 4)
                } else if tienda.rankingGrupos.isEmpty {
                    Vacio(titulo: "Todavía no hay grupos", detalle: "El primero que gane un vs aparece acá.")
                }
                let mios = Set(tienda.grupos.map { $0.id })
                ForEach(Array(tienda.rankingGrupos.enumerated()), id: \.element.id) { indice, fila in
                    HStack(spacing: 12) {
                        Text("\(indice + 1)").font(.headline).foregroundStyle(indice < 3 ? Tema.lima : Tema.tenue).frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(fila.nombre).fontWeight(mios.contains(fila.id) ? .bold : .semibold)
                            Text("\(fila.ganados)G \(fila.empatados)E \(fila.perdidos)P\(fila.zona.isEmpty ? "" : " · " + fila.zona)").font(.caption).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        Text("\(fila.puntos)").font(.headline).foregroundStyle(Tema.lima)
                    }
                    .padding(12)
                    .background(mios.contains(fila.id) ? Tema.fondo : Tema.panel)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(mios.contains(fila.id) ? Tema.lima : Color.clear, lineWidth: 1))
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Ranking")
        .tituloChico()
        .task {
            await tienda.cargarRankingGrupos()
            cargando = false
        }
    }
}

/// Una encuesta del grupo: tocás una opción para votar. Si es de día y hora, quien la armó crea el partido con la ganadora.
/// Se usa en el grupo y arriba del chat del grupo.
struct TarjetaEncuesta: View {
    let encuesta: Encuesta
    @Environment(Tienda.self) var tienda

    var body: some View {
    let total = encuesta.votos.count
    let mio = encuesta.votos[tienda.perfil.id]
    let abierta = encuesta.abierta()
    let esMia = encuesta.autorId == tienda.perfil.id
    VStack(alignment: .leading, spacing: 8) {
        HStack {
            Text(encuesta.pregunta).fontWeight(.semibold)
            Spacer()
            if !abierta {
                Text("Cerrada").font(.caption).fontWeight(.bold).foregroundStyle(Tema.barra)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(Tema.tenue).clipShape(Capsule())
            }
        }
        Text("\(encuesta.autorNombre) · \(total == 1 ? "1 voto" : "\(total) votos")").font(.caption).foregroundStyle(Tema.tenue)
        ForEach(0..<encuesta.opciones.count, id: \.self) { i in
            let n = encuesta.cuantos(i)
            let paso = encuesta.vencida(i)
            Button { tienda.votar(i, en: encuesta) } label: {
                HStack {
                    Text(encuesta.opciones[i]).fontWeight(mio == i ? .bold : .regular)
                        .strikethrough(paso)
                    if paso { Text("ya pasó").font(.caption).foregroundStyle(Tema.tenue) }
                    Spacer()
                    Text("\(n)").fontWeight(.bold)
                }
                .foregroundStyle(mio == i ? Tema.barra : Color.white)
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(mio == i ? Tema.lima : Tema.fondo)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .disabled(!abierta || paso)
            .opacity(paso ? 0.5 : 1.0)
        }
        // Votación de horario: quien la armó crea el partido con el que más votos tiene (si ese horario no pasó).
        if encuesta.esHorario && esMia, let gana = encuesta.ganadoraVigente() {
            BotonPrincipal(texto: "Armar el partido: \(encuesta.opciones[gana])") { tienda.armarDesdeVotacion(encuesta, opcion: gana) }
        }
        if esMia && abierta {
            Button("Cerrar encuesta") { tienda.cerrarEncuesta(encuesta) }
                .font(.footnote).foregroundStyle(Tema.tenue)
        }
    }
    .padding(12)
    .background(Tema.panel)
    .clipShape(RoundedRectangle(cornerRadius: 10))
    .animation(.easeInOut(duration: 0.2), value: encuesta.votos)
    }
}

/// Para quien creó el grupo: el link para mandar al WhatsApp del grupo. Con el link, cada uno entra solo.
struct InvitarPorLink: View {
    let grupo: Grupo
    @Environment(Tienda.self) var tienda
    @State private var link: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Invitar por link").font(.headline)
            Text("Mandalo al grupo de WhatsApp: el que lo toca entra solo, sin que lo agregues de a uno.")
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
            if link.isEmpty {
                BotonSecundario(texto: "Crear el link", fondo: Tema.fondo) {
                    Task { @MainActor in link = await tienda.linkGrupo(grupo.id) ?? "" }
                }
            } else {
                ShareLink(item: "Sumate a \(grupo.nombre) en One: \(link)") {
                    Text("Compartir el link").font(.headline).foregroundStyle(Tema.barra)
                        .frame(maxWidth: .infinity).frame(height: 50)
                        .background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 10))
                }
                Button("Cambiar el link (el viejo deja de servir)") {
                    Task { @MainActor in
                        if let nuevo = await tienda.cambiarLinkGrupo(grupo.id) { link = nuevo }
                    }
                }
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .onAppear { if !grupo.codigo.isEmpty { link = "https://uchalabs.pages.dev/g/\(grupo.codigo)" } }
    }
}
