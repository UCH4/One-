import SwiftUI

// Pestaña "Competir": torneos y ranking.
struct CompetirView: View {
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    // 0 es "Torneos" y 1 es "Ranking".
    @State private var solapa: Int = 0
    @State private var crear: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(solapa == 0 ? "Torneos" : "Ranking").font(Tema.titular(36))
                Solapas(nombres: ["Torneos", "Ranking"], elegida: $solapa)
                if solapa == 0 {
                    torneos
                } else {
                    RankingView()
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo)
        .sheet(isPresented: $crear) { CrearTorneoView() }
    }

    private var torneos: some View {
        VStack(alignment: .leading, spacing: 12) {
            BotonPrincipal(texto: "Armar un torneo", activo: !tienda.sinConexion) { crear = true }
            if tienda.torneosVisibles.isEmpty {
                Vacio(titulo: "Todavía no hay torneos", detalle: "Armá el primero: una liga de 3 a 8 equipos, todos contra todos.")
            }
            ForEach(tienda.torneosVisibles) { torneo in
                Button {
                    abrir(.torneo(torneo.id))
                } label: {
                    FilaTorneo(torneo: torneo)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// Tarjeta de un torneo en la lista.
struct FilaTorneo: View {
    let torneo: Torneo

    var body: some View {
        HStack(spacing: 14) {
            Icono(nombre: Icono.trofeo, tamano: 24.0, color: Tema.lima).frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(torneo.nombre).font(.headline)
                Text("\(torneo.formatoYTipo) en \(torneo.zona), desde \(Fechas.dia(torneo.fecha))")
                    .font(.subheadline)
                    .foregroundStyle(Tema.tenue)
                Text(torneo.estado.nombre).font(.footnote).fontWeight(.semibold).foregroundStyle(torneo.estado == .cancelado ? Tema.aviso : Tema.lima)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(Tema.tenue)
        }
        .foregroundStyle(Color.white)
        .padding(12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: Crear

struct CrearTorneoView: View {
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @State private var nombre: String = ""
    @State private var formato: Formato = .cinco
    @State private var tipo: TipoPartido = .abierto
    @State private var maxEquipos: Int = 6
    // Arranca en una semana.
    @State private var fecha: Date = Date().addingTimeInterval(7.0 * 86400.0)
    // nil: la zona del perfil.
    @State private var lugar: Lugar? = nil
    @State private var elegirZona: Bool = false

    private var zona: String { lugar?.zona ?? tienda.perfil.zona }

    private var pendiente: String? {
        if tienda.sinConexion { return "Necesitás internet para armar un torneo." }
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty { return "Ponele un nombre." }
        if Moderacion.ofensivo(nombre) { return Moderacion.aviso }
        if fecha <= Date() { return "La fecha tiene que ser futura." }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    Text("Armar torneo").font(Tema.titular(30))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Text("Cerrar").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                TextField("Nombre del torneo", text: $nombre, prompt: Text("Nombre del torneo").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                VStack(alignment: .leading, spacing: 8) {
                    Text("Formato").font(.headline)
                    HStack(spacing: 8) {
                        ForEach(Formato.allCases) { opcion in
                            Button {
                                formato = opcion
                            } label: {
                                Text(opcion.nombre)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(formato == opcion ? Tema.barra : Color.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(formato == opcion ? Tema.lima : Tema.panel)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .seleccionado(formato == opcion)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quiénes juegan").font(.headline)
                    HStack(spacing: 8) {
                        ForEach(TipoPartido.allCases) { opcion in
                            Button {
                                tipo = opcion
                            } label: {
                                Text(opcion.nombre)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(tipo == opcion ? Tema.barra : Color.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(tipo == opcion ? Tema.lima : Tema.panel)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                            .seleccionado(tipo == opcion)
                        }
                    }
                }
                Stepper("Hasta \(maxEquipos) equipos", onIncrement: { maxEquipos = min(8, maxEquipos + 1) }, onDecrement: { maxEquipos = max(3, maxEquipos - 1) })
                Button {
                    elegirZona = true
                } label: {
                    HStack {
                        Text("Zona").foregroundStyle(Color.white)
                        Spacer()
                        Text(zona).foregroundStyle(Tema.lima)
                    }
                    .frame(minHeight: 44)
                    .tocableEntero()
                }
                .buttonStyle(.plain)
                DatePicker("Primera fecha", selection: $fecha, displayedComponents: [.date, .hourAndMinute])
                Text("Cada equipo juega una vez contra cada uno. Vos cargás los resultados y la tabla se arma sola.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                if let pendiente {
                    Text(pendiente).font(.footnote).foregroundStyle(Tema.tenue)
                }
                BotonPrincipal(texto: "Abrir inscripción", activo: pendiente == nil) {
                    if tienda.crearTorneo(nombre: nombre, formato: formato, tipo: tipo, maxEquipos: maxEquipos, zona: zona, lugar: lugar?.punto ?? tienda.perfil.punto, fecha: fecha) {
                        dismiss()
                    }
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .sheet(isPresented: $elegirZona) {
            ElegirZonaView(actual: lugar) { elegido in
                var copia = elegido
                copia.zona = elegido.zona.isEmpty ? "Zona marcada" : elegido.zona
                lugar = copia
            }
        }
    }
}

// MARK: Detalle

struct TorneoView: View {
    let torneoId: String
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @State private var nombreEquipo: String = ""
    @State private var anotandoEquipo: Bool = false
    // Partido del fixture al que se le carga el resultado.
    @State private var resultado: PartidoTorneo? = nil
    @State private var confirmarCancelar: Bool = false
    // Imagen del campeón ya armada, para compartir en iPhone.
    @State private var cartel: URL? = nil

    var body: some View {
        ScrollView {
            if let torneo = tienda.torneo(torneoId) {
                contenido(torneo)
            } else {
                Vacio(titulo: "Este torneo ya no está", detalle: "Puede que lo hayan cancelado.")
            }
        }
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .navigationTitle("Torneo")
        .tituloChico()
        .onAppear { tienda.abrirTorneo(torneoId) }
        .onDisappear { tienda.cerrarTorneo(torneoId) }
        .sheet(item: $resultado) { partido in
            ResultadoView(torneoId: torneoId, partido: partido)
        }
        .sheet(isPresented: $anotandoEquipo) { anotarEquipo }
        .confirmationDialog("¿Cancelar el torneo?", isPresented: $confirmarCancelar, titleVisibility: .visible) {
            Button("Cancelar torneo", role: .destructive) { tienda.cancelarTorneo(torneoId) }
            Button("Volver", role: .cancel) { }
        }
    }

    private func contenido(_ torneo: Torneo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(torneo.nombre).font(Tema.titular(34))
                Text("\(torneo.formatoYTipo) en \(torneo.zona)").foregroundStyle(Tema.tenue)
                Text("Desde \(Fechas.dia(torneo.fecha)) \(Fechas.hora(torneo.fecha)). Organiza \(tienda.esOrganizador(torneo) ? "vos" : torneo.organizadorNombre).")
                    .foregroundStyle(Tema.tenue)
                Text(torneo.estado.nombre).fontWeight(.semibold).foregroundStyle(torneo.estado == .cancelado ? Tema.aviso : Tema.lima)
                MenuModeracion(usuarioId: torneo.organizadorId, nombre: torneo.organizadorNombre, contexto: "torneo:\(torneo.id)", etiqueta: "Agregar de amigo, reportar o bloquear")
            }
            // Chat para organizarse: quien organiza y los anotados.
            if tienda.puedeChatearTorneo(torneo) {
                BotonSecundario(texto: "Chat del torneo") { abrir(.chatTorneo(torneo.id)) }
            }
            switch torneo.estado {
            case .inscripcion: inscripcion(torneo)
            case .jugando, .terminado: juego(torneo)
            case .cancelado: EmptyView()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(Color.white)
        .padding(20)
    }

    // MARK: Inscripción

    @ViewBuilder private func inscripcion(_ torneo: Torneo) -> some View {
        let equipos = tienda.equipos(torneo.id)
        let mia = tienda.miInscripcion(torneo.id)
        VStack(alignment: .leading, spacing: 12) {
            Text("Equipos (\(equipos.count) de \(torneo.maxEquipos))").font(.headline)
            if equipos.isEmpty {
                Text("Todavía no se anotó ninguno.").foregroundStyle(Tema.tenue)
            }
            ForEach(equipos) { equipo in
                tarjetaEquipo(torneo, equipo, mia: mia)
            }
            // Invitaciones que me hicieron los capitanes.
            ForEach(tienda.invitacionesParaMi(torneo.id)) { invitacion in
                VStack(alignment: .leading, spacing: 8) {
                    Text("Te invitaron a \(invitacion.nombreEquipo)").font(.headline).foregroundStyle(Tema.lima)
                    HStack(spacing: 10) {
                        BotonPrincipal(texto: "Sumarme") { tienda.responderInvitacion(invitacion, aceptar: true) }
                        BotonSecundario(texto: "No, gracias", fondo: Tema.fondo) { tienda.responderInvitacion(invitacion, aceptar: false) }
                    }
                }
                .padding(12)
                .background(Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            let sueltos = tienda.sueltos(torneo.id)
            if !sueltos.isEmpty {
                Text("Sin equipo (\(sueltos.count))").font(.headline)
                Text("Usá el chat del torneo para armar equipo, o esperá que un capitán te invite.").font(.footnote).foregroundStyle(Tema.tenue)
                ForEach(sueltos) { suelto in
                    filaSuelto(torneo, suelto, equipos: equipos)
                }
            }
            // Qué puedo hacer yo.
            if let mia {
                Text(mia.equipo == mia.id ? "Sos capitán de \(tienda.nombreEquipo(torneo.id, mia.id))." : (tienda.sueltos(torneo.id).contains(where: { $0.id == mia.id }) ? "Estás anotado sin equipo." : "Jugás en \(tienda.nombreEquipo(torneo.id, mia.equipo))."))
                    .foregroundStyle(Tema.lima)
                BotonSecundario(texto: mia.equipo == mia.id ? "Dar de baja mi equipo" : "Salir del torneo", color: Tema.aviso) { tienda.salirDelTorneo(torneo.id) }
            } else {
                BotonPrincipal(texto: "Anotar mi equipo", activo: equipos.count < torneo.maxEquipos && !tienda.sinConexion) {
                    nombreEquipo = ""
                    anotandoEquipo = true
                }
                BotonSecundario(texto: "Anotarme sin equipo") { tienda.sumarme(torneo.id, a: "") }
            }
            ComoSeJuega(torneo: torneo, anotados: equipos.count)
            if tienda.esOrganizador(torneo) {
                Text("Organizador").font(.headline).padding(.top, 8)
                BotonPrincipal(texto: "Cerrar inscripción y armar fixture", activo: equipos.count >= 3) { tienda.empezarTorneo(torneo.id) }
                if equipos.count < 3 {
                    Text("Hacen falta al menos 3 equipos.").font(.footnote).foregroundStyle(Tema.tenue)
                }
                BotonSecundario(texto: "Cancelar torneo", color: Tema.aviso) { confirmarCancelar = true }
            }
        }
    }

    private func tarjetaEquipo(_ torneo: Torneo, _ equipo: Equipo, mia: Inscripto?) -> some View {
        let jugadores = tienda.jugadores(equipo)
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(equipo.nombre).font(.headline)
                Spacer()
                Text("\(jugadores.count) de \(tienda.cupoEquipo(torneo))").font(.footnote).foregroundStyle(Tema.tenue)
                // Para reportar el nombre del equipo: responde su capitán.
                MenuModeracion(usuarioId: equipo.id, nombre: jugadores.first(where: { $0.id == equipo.id })?.nombre ?? equipo.nombre, contexto: "torneo:\(torneo.id)")
            }
            Text(jugadores.map { $0.id == equipo.id ? "\($0.nombre) (capitán)" : $0.nombre }.joined(separator: ", "))
                .font(.subheadline)
                .foregroundStyle(Tema.tenue)
            // A un equipo se entra solo si el capitán invita: anotate sin equipo y te ve en la lista.
            if mia?.equipo != equipo.id && mia?.equipo != mia?.id && jugadores.count < tienda.cupoEquipo(torneo) {
                Text(mia == nil ? "Para entrar, anotate sin equipo: el capitán te invita." : "Para entrar, el capitán te tiene que invitar.")
                    .font(.footnote).foregroundStyle(Tema.tenue)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func filaSuelto(_ torneo: Torneo, _ suelto: Inscripto, equipos: [Equipo]) -> some View {
        HStack {
            Text(suelto.nombre)
            // Para agregarlo de amigo, reportarlo o bloquearlo.
            MenuModeracion(usuarioId: suelto.id, nombre: suelto.nombre, contexto: "torneo:\(torneo.id)")
            Spacer()
            // Un capitán con lugar lo invita a su equipo.
            if suelto.id != tienda.perfil.id && tienda.puedoInvitar(torneo) {
                if tienda.yaInvite(torneo.id, suelto.id) {
                    Text("Invitado").font(.footnote).foregroundStyle(Tema.tenue)
                } else {
                    Button {
                        tienda.invitar(torneo.id, suelto)
                    } label: {
                        Text("Invitar").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 40)
                    }
                    .buttonStyle(.plain)
                }
            }
            // El organizador lo ubica en un equipo.
            if tienda.esOrganizador(torneo) && !equipos.isEmpty {
                Menu {
                    ForEach(equipos) { equipo in
                        Button(equipo.nombre) { tienda.ubicar(suelto, en: equipo.id) }
                    }
                } label: {
                    Text("Ubicar").fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minHeight: 40)
                }
            }
        }
    }

    private var anotarEquipo: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Anotar equipo").font(Tema.titular(30))
            Text("Quedás como capitán. Tus compañeros se suman desde este torneo.").foregroundStyle(Tema.tenue)
            TextField("Nombre del equipo", text: $nombreEquipo, prompt: Text("Nombre del equipo").foregroundStyle(Tema.tenue))
                .textFieldStyle(.plain)
                .enCampo()
            if Moderacion.ofensivo(nombreEquipo) {
                Text(Moderacion.aviso).font(.footnote).foregroundStyle(Tema.aviso)
            }
            BotonPrincipal(texto: "Anotar", activo: !nombreEquipo.trimmingCharacters(in: .whitespaces).isEmpty && !Moderacion.ofensivo(nombreEquipo)) {
                tienda.anotarEquipo(torneoId, nombre: nombreEquipo)
                anotandoEquipo = false
            }
            BotonSecundario(texto: "Volver") { anotandoEquipo = false }
            Spacer()
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
    }

    // MARK: En juego

    @ViewBuilder private func juego(_ torneo: Torneo) -> some View {
        let organizo = tienda.esOrganizador(torneo) && torneo.estado == .jugando
        let tabla = tienda.tabla(torneo)
        let miEquipo = tienda.miInscripcion(torneo.id)?.equipo ?? ""
        if let campeon = Fixture.campeon(torneo.partidos) {
            HStack(spacing: 10) {
                Image(systemName: "trophy.fill").font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Campeón").font(.caption).fontWeight(.semibold)
                    Text(tienda.nombreEquipo(torneo.id, campeon) + (campeon == miEquipo ? " · ¡son ustedes!" : "")).font(.headline)
                }
                Spacer()
            }
            .foregroundStyle(Tema.barra)
            .padding(14)
            .background(Tema.lima)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            botonCompartirCampeon(torneo, campeon: campeon)
        }
        // Dónde está mi equipo, bien a la vista.
        if let puesto = tabla.firstIndex(where: { $0.id == miEquipo }) {
            let fila = tabla[puesto]
            VStack(alignment: .leading, spacing: 4) {
                Text(fila.nombre).font(.headline).foregroundStyle(Tema.barra)
                Text("\(torneo.estado == .terminado ? "Terminaron" : "Van") \(puesto + 1)° de \(tabla.count) · \(fila.puntos) pts · \(fila.ganados)G \(fila.empatados)E \(fila.perdidos)P")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.barra)
                if let proximo = torneo.partidos.filter({ !$0.jugado && ($0.local == miEquipo || $0.visitante == miEquipo) }).min(by: { $0.ronda < $1.ronda }) {
                    let rival = proximo.local == miEquipo ? proximo.visitante : proximo.local
                    Text("Próximo: vs \(tienda.nombreEquipo(torneo.id, rival)), \(Fixture.nombreRonda(proximo.ronda).lowercased()) (\(Fechas.dia(Fixture.dia(proximo.ronda, partidos: torneo.partidos, inicio: torneo.fecha))))")
                        .font(.footnote).foregroundStyle(Tema.barra)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.lima)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        VStack(alignment: .leading, spacing: 10) {
            Text("Tabla").font(.headline)
            TablaView(filas: tabla, resaltar: miEquipo)
        }
        LlaveView(torneo: torneo, tabla: tabla, miEquipo: miEquipo)
        VStack(alignment: .leading, spacing: 10) {
            Text("Fixture").font(.headline)
            if organizo {
                Text("Tocá un partido para cargar el resultado. Si los dos capitanes cargan lo mismo, se carga solo.").font(.footnote).foregroundStyle(Tema.tenue)
            } else if torneo.estado == .jugando && tienda.equipos(torneo.id).contains(where: { $0.id == tienda.perfil.id }) {
                Text("Sos capitán: tocá tu partido para cargar cómo salió. Si el otro capitán carga lo mismo, queda en la tabla.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            // Agrupa los partidos por fecha.
            ForEach(rondas(torneo), id: \.self) { ronda in
                Text("\(Fixture.nombreRonda(ronda)) · \(Fechas.dia(Fixture.dia(ronda, partidos: torneo.partidos, inicio: torneo.fecha))) · \(torneo.zona)")
                    .font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.tenue).padding(.top, 4)
                ForEach(torneo.partidos.filter { $0.ronda == ronda }) { partido in
                    let capitan = torneo.estado == .jugando && !partido.jugado && tienda.miEquipoComoCapitan(partido, torneoId: torneo.id) != nil
                    Button {
                        if organizo || capitan { resultado = partido }
                    } label: {
                        VStack(spacing: 2) {
                            filaPartido(torneo, partido)
                            estadoCargas(torneo, partido)
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!organizo && !capitan)
                }
            }
        }
        if organizo {
            let todoJugado = torneo.partidos.filter({ !$0.jugado }).isEmpty
            let hayFaseFinal = torneo.partidos.contains(where: { $0.esFaseFinal })
            if todoJugado && !hayFaseFinal && tabla.count >= 2 {
                BotonPrincipal(texto: "Armar fase final") { tienda.armarFaseFinal(torneo.id) }
                Text("Terminó la liga: se arman \(tabla.count >= 4 ? "las semis (1° vs 4° y 2° vs 3°)" : "la final (1° vs 2°)") con la tabla.")
                    .font(.footnote).foregroundStyle(Tema.tenue)
                BotonSecundario(texto: "Terminar sin fase final") { tienda.terminarTorneo(torneo.id) }
            } else {
                BotonPrincipal(texto: "Terminar torneo", activo: todoJugado) { tienda.terminarTorneo(torneo.id) }
            }
            BotonSecundario(texto: "Cancelar torneo", color: Tema.aviso) { confirmarCancelar = true }
        }
    }

    private func cartelDe(_ torneo: Torneo, campeon: String) -> CartelCampeon {
        let final = torneo.partidos.first(where: { $0.ronda == Fixture.rondaFinal })
        var texto = ""
        if let final, let gl = final.golesLocal, let gv = final.golesVisitante {
            texto = "Final: \(tienda.nombreEquipo(torneo.id, final.local)) \(gl) - \(gv) \(tienda.nombreEquipo(torneo.id, final.visitante))"
        }
        return CartelCampeon(torneo: torneo.nombre, campeon: tienda.nombreEquipo(torneo.id, campeon), final: texto, detalle: "\(torneo.formatoYTipo) en \(torneo.zona)")
    }

    /// Compartir el campeón como imagen para historias.
    @ViewBuilder private func botonCompartirCampeon(_ torneo: Torneo, campeon: String) -> some View {
        let c = cartelDe(torneo, campeon: campeon)
        #if SKIP
        BotonSecundario(texto: "Compartir el campeón") { compartirCampeonAndroid(torneo: c.torneo, campeon: c.campeon, final: c.final, detalle: c.detalle) }
        #elseif canImport(UIKit)
        Group {
            if let cartel {
                ShareLink(item: cartel) {
                    Text("Compartir el campeón").fontWeight(.semibold).foregroundStyle(Color.white)
                        .frame(maxWidth: .infinity).frame(height: Tema.altoCampo)
                        .background(Tema.panel).clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .task(id: campeon) { cartel = CartelCampeon.guardar(c) }
        #endif
    }

    /// Qué cargaron los capitanes de un partido que todavía no está en la tabla.
    @ViewBuilder private func estadoCargas(_ torneo: Torneo, _ partido: PartidoTorneo) -> some View {
        let cargas = tienda.resultados(torneo.id, partido.id)
        if !partido.jugado && !cargas.isEmpty {
            let texto: String = cargas.count == 1
                ? "\(tienda.nombreEquipo(torneo.id, cargas[0].equipo)) cargó \(cargas[0].golesLocal)-\(cargas[0].golesVisitante). Falta el otro capitán."
                : (Fixture.coinciden(partido, cargas) != nil ? "Los dos capitanes coinciden: lo confirma el organizador." : "Los capitanes no coinciden: decide el organizador.")
            Text(texto).font(.caption).foregroundStyle(Fixture.coinciden(partido, cargas) == nil && cargas.count > 1 ? Tema.aviso : Tema.tenue)
        }
    }

    private func rondas(_ torneo: Torneo) -> [Int] {
        Array(Set(torneo.partidos.map { $0.ronda })).sorted()
    }

    private func filaPartido(_ torneo: Torneo, _ partido: PartidoTorneo) -> some View {
        HStack {
            Text(tienda.nombreEquipo(torneo.id, partido.local)).frame(maxWidth: .infinity, alignment: .trailing)
            Text(partido.jugado ? "\(partido.golesLocal ?? 0) - \(partido.golesVisitante ?? 0)" : "vs")
                .font(.headline)
                .foregroundStyle(partido.jugado ? Tema.lima : Tema.tenue)
                .frame(width: 64)
            Text(tienda.nombreEquipo(torneo.id, partido.visitante)).frame(maxWidth: .infinity, alignment: .leading)
        }
        .font(.subheadline)
        .padding(.vertical, 10)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Tabla de posiciones: puntos, partidos jugados y diferencia de gol.
struct TablaView: View {
    let filas: [FilaTabla]
    // Id de mi equipo, para marcarlo ("" si no juego).
    var resaltar: String = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Equipo").frame(maxWidth: .infinity, alignment: .leading)
                Text("PJ").frame(width: 34)
                Text("DG").frame(width: 40)
                Text("Pts").frame(width: 40)
            }
            .font(.footnote)
            .foregroundStyle(Tema.tenue)
            .padding(.vertical, 6)
            ForEach(Array(filas.enumerated()), id: \.element.id) { indice, fila in
                HStack {
                    Text("\(indice + 1). \(fila.nombre)\(fila.id == resaltar ? "  · vos" : "")")
                        .fontWeight(fila.id == resaltar ? .bold : .regular)
                        .foregroundStyle(fila.id == resaltar ? Tema.lima : Color.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text("\(fila.jugados)").frame(width: 34)
                    Text(fila.diferencia > 0 ? "+\(fila.diferencia)" : "\(fila.diferencia)").frame(width: 40)
                    Text("\(fila.puntos)").fontWeight(.bold).foregroundStyle(Tema.lima).frame(width: 40)
                }
                .padding(.vertical, 8)
                Rectangle().fill(Tema.linea).frame(height: 1)
            }
        }
        .padding(.horizontal, 12)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// El organizador carga los goles de un partido.
struct ResultadoView: View {
    let torneoId: String
    let partido: PartidoTorneo
    @Environment(Tienda.self) var tienda
    @Environment(\.dismiss) var dismiss
    @State private var local: Int = 0
    @State private var visitante: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Resultado").font(Tema.titular(30))
            Stepper("\(tienda.nombreEquipo(torneoId, partido.local)): \(local)", onIncrement: { local = min(99, local + 1) }, onDecrement: { local = max(0, local - 1) })
            Stepper("\(tienda.nombreEquipo(torneoId, partido.visitante)): \(visitante)", onIncrement: { visitante = min(99, visitante + 1) }, onDecrement: { visitante = max(0, visitante - 1) })
            if partido.esFaseFinal {
                Text(local == visitante ? "En la fase final tiene que haber un ganador: sumá los penales al resultado." : "Si hubo penales, sumalos al resultado.")
                    .font(.footnote).foregroundStyle(local == visitante ? Tema.aviso : Tema.tenue)
            }
            let organizo = tienda.torneo(torneoId).map { tienda.esOrganizador($0) } ?? false
            if !organizo {
                Text("Si el otro capitán carga lo mismo, queda en la tabla. Si no, decide el organizador.").font(.footnote).foregroundStyle(Tema.tenue)
            }
            BotonPrincipal(texto: "Guardar resultado", activo: !tienda.sinConexion && !(partido.esFaseFinal && local == visitante)) {
                if organizo {
                    tienda.cargarResultado(torneoId, partidoId: partido.id, local: local, visitante: visitante)
                } else {
                    tienda.proponerResultado(torneoId, partido: partido, local: local, visitante: visitante)
                }
                dismiss()
            }
            BotonSecundario(texto: "Volver") { dismiss() }
            Spacer()
        }
        .foregroundStyle(Color.white)
        .padding(20)
        .background(Tema.fondo, ignoresSafeAreaEdges: .all)
        .onAppear {
            local = partido.golesLocal ?? 0
            visitante = partido.golesVisitante ?? 0
        }
    }
}

// MARK: Ranking

/// Quién jugó más partidos: en general, en mi municipio o entre mis amigos, y por posición.
struct RankingView: View {
    @Environment(Tienda.self) var tienda
    // 0 general, 1 mi zona, 2 amigos.
    @State private var alcance: Int = 0
    @State private var posicion: Posicion? = nil

    var body: some View {
        let filas = tienda.rankingFiltrado(alcance: alcance, posicion: posicion)
        VStack(alignment: .leading, spacing: 12) {
            EquipoSemanaView()
            Text("Temporada: los partidos de los últimos \(Int(Ranking.diasTemporada)) días.").font(.footnote).foregroundStyle(Tema.tenue)
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { opcion in
                    Button {
                        alcance = opcion
                    } label: {
                        Text(nombreAlcance(opcion))
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .lineLimit(1)
                            .foregroundStyle(alcance == opcion ? Tema.barra : Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(alcance == opcion ? Tema.lima : Tema.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .seleccionado(alcance == opcion)
                }
            }
            Menu {
                Button("Todas las posiciones") { posicion = nil }
                ForEach(Posicion.allCases) { opcion in
                    Button(opcion.nombre) { posicion = opcion }
                }
            } label: {
                HStack {
                    Text("Posición").foregroundStyle(Color.white)
                    Spacer()
                    Text(posicion?.nombre ?? "Todas").foregroundStyle(Tema.lima)
                    Image(systemName: "chevron.down").foregroundStyle(Tema.lima)
                }
                .frame(minHeight: 44)
            }
            Text("Suma un punto cada partido que jugaste u organizaste. Tocá la estrella para agregar amigos.")
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
            if tienda.cargandoRanking && tienda.ranking.isEmpty {
                ProgressView().frame(maxWidth: .infinity).padding(.vertical, 24)
            } else if filas.isEmpty {
                Vacio(titulo: "Nadie en este ranking", detalle: alcance == 2 ? "Agregá amigos desde el ranking general." : "Cuando se jueguen partidos, acá aparece quién jugó más.")
            }
            ForEach(Array(filas.enumerated()), id: \.element.id) { indice, fila in
                filaRanking(indice + 1, fila)
            }
        }
        .task { await tienda.cargarRanking() }
    }

    private func nombreAlcance(_ opcion: Int) -> String {
        switch opcion {
        case 1: return Ranking.municipio(tienda.perfil.zona)
        case 2: return "Amigos"
        default: return "General"
        }
    }

    private func filaRanking(_ puesto: Int, _ fila: Puntaje) -> some View {
        let soyYo = fila.id == tienda.perfil.id
        return HStack(spacing: 12) {
            Text("\(puesto)").font(Tema.titular(24)).foregroundStyle(puesto <= 3 ? Tema.lima : Tema.tenue).frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(soyYo ? "\(fila.nombre) (vos)" : fila.nombre).font(.headline)
                Text(fila.posicion.map { "\($0.nombre), \(fila.zona)" } ?? fila.zona).font(.footnote).foregroundStyle(Tema.tenue)
            }
            Spacer()
            Text("\(fila.partidos)").font(Tema.titular(24))
            if !soyYo {
                Button {
                    tienda.alternarAmigo(fila.id, nombre: fila.nombre)
                } label: {
                    Image(systemName: tienda.esAmigo(fila.id) ? "star.fill" : "star")
                        .foregroundStyle(Tema.lima)
                        .frame(width: 40, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tienda.esAmigo(fila.id) ? "Sacar de amigos" : "Agregar a amigos")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(soyYo ? Tema.cesped : Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Antes de arrancar: cómo va a ser el torneo según cuántos equipos se anoten.
struct ComoSeJuega: View {
    let torneo: Torneo
    let anotados: Int

    var body: some View {
        // Con menos de 3 anotados, muestra cómo sería lleno.
        let cantidad = anotados >= 3 ? anotados : torneo.maxEquipos
        let r = Fixture.resumen(cantidad)
        VStack(alignment: .leading, spacing: 8) {
            Text("Cómo se juega").font(.headline)
            Text("Todos contra todos. Con \(cantidad) equipos\(anotados >= 3 ? "" : " (si se llena)"): \(r.fechas) fechas y \(r.partidos) partidos, cada equipo juega \(r.porEquipo).\(cantidad % 2 == 1 ? " Como son impares, uno descansa cada fecha." : "")")
                .font(.footnote).foregroundStyle(Tema.tenue)
            ForEach(1...max(1, r.fechas), id: \.self) { ronda in
                HStack {
                    Text("Fecha \(ronda)").fontWeight(.semibold)
                    Spacer()
                    Text("\(Fechas.dia(Fixture.diaDeFecha(ronda, inicio: torneo.fecha))) · \(torneo.zona)").foregroundStyle(Tema.tenue)
                }
                .font(.footnote)
            }
            Text(cantidad >= 4 ? "Después, los 4 primeros juegan semifinal (1° vs 4° y 2° vs 3°) y la final." : "Después, los 2 primeros juegan la final.")
                .font(.footnote).foregroundStyle(Tema.tenue)
            Text("Las fechas son estimadas (una por semana) y la cancha la confirma quien organiza por el chat.")
                .font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

/// Árbol de la fase final, armado con la tabla de hoy.
struct LlaveView: View {
    let torneo: Torneo
    let tabla: [FilaTabla]
    let miEquipo: String
    @Environment(Tienda.self) var tienda

    var body: some View {
        let reales = torneo.partidos.filter { $0.esFaseFinal }
        let semis = reales.filter { $0.ronda == Fixture.rondaSemi }
        let final = reales.first(where: { $0.ronda == Fixture.rondaFinal })
        let cruces = reales.isEmpty ? Fixture.llave(tabla) : (semis.isEmpty ? [[final?.local ?? "", final?.visitante ?? ""]] : semis.map { [$0.local, $0.visitante] })
        if !cruces.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(reales.isEmpty ? "Fase final si terminara hoy" : "Fase final").font(.headline)
                HStack(alignment: .center, spacing: 10) {
                    // Semis (o directamente la final con 2 o 3 equipos).
                    VStack(spacing: 14) {
                        ForEach(Array(cruces.enumerated()), id: \.offset) { indice, cruce in
                            VStack(spacing: 0) {
                                caja(cruce[0], puesto: posicion(cruce[0]), goles: goles(reales, cruce[0], semis.isEmpty ? Fixture.rondaFinal : Fixture.rondaSemi))
                                Rectangle().fill(Tema.linea).frame(height: 1)
                                caja(cruce[1], puesto: posicion(cruce[1]), goles: goles(reales, cruce[1], semis.isEmpty ? Fixture.rondaFinal : Fixture.rondaSemi))
                            }
                            .background(Tema.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .overlay(alignment: .topLeading) {
                                Text(cruces.count == 2 ? "Semi \(indice + 1)" : "Final").font(.caption2).foregroundStyle(Tema.tenue).offset(y: -16)
                            }
                        }
                    }
                    if cruces.count == 2 {
                        Rectangle().fill(Tema.linea).frame(width: 16, height: 2)
                        VStack(spacing: 4) {
                            Text("Final").font(.caption2).foregroundStyle(Tema.tenue)
                            Text(textoFinal(final))
                                .font(.footnote)
                                .multilineTextAlignment(.center)
                                .padding(10)
                                .frame(maxWidth: .infinity)
                                .background(Tema.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .frame(maxWidth: 130)
                    }
                }
                .padding(.top, 12)
            }
        }
    }

    private func posicion(_ id: String) -> Int { (tabla.firstIndex(where: { $0.id == id }) ?? 0) + 1 }

    /// Goles de un equipo en su cruce de esa ronda, si ya se jugó.
    private func goles(_ reales: [PartidoTorneo], _ id: String, _ ronda: Int) -> Int? {
        guard let p = reales.first(where: { $0.ronda == ronda && ($0.local == id || $0.visitante == id) }) else { return nil }
        return p.local == id ? p.golesLocal : p.golesVisitante
    }

    private func textoFinal(_ final: PartidoTorneo?) -> String {
        guard let final else { return "Ganador semi 1\nvs\nGanador semi 2" }
        let a = tienda.nombreEquipo(torneo.id, final.local)
        let b = tienda.nombreEquipo(torneo.id, final.visitante)
        if final.jugado { return "\(a) \(final.golesLocal ?? 0)\n\(b) \(final.golesVisitante ?? 0)" }
        return "\(a)\nvs\n\(b)"
    }

    private func caja(_ id: String, puesto: Int, goles: Int? = nil) -> some View {
        HStack {
            Text("\(puesto)°").font(.caption).foregroundStyle(Tema.tenue).frame(width: 26)
            Text(tienda.nombreEquipo(torneo.id, id)).font(.footnote).fontWeight(id == miEquipo ? .bold : .regular)
                .foregroundStyle(id == miEquipo ? Tema.lima : Color.white)
                .lineLimit(1)
            Spacer()
            if let goles { Text("\(goles)").font(.footnote).fontWeight(.bold).foregroundStyle(Tema.lima) }
        }
        .padding(.horizontal, 10)
        .frame(height: 40)
    }
}


/// Cartel del campeón para compartir en historias. En Android se dibuja igual en CampeonAndroid.kt.
struct CartelCampeon: View {
    let torneo: String
    let campeon: String
    let final: String
    let detalle: String

    var body: some View {
        VStack(spacing: 10) {
            Spacer()
            Icono(nombre: Icono.trofeo, tamano: 72.0, color: Tema.lima)
            Text("CAMPEÓN").font(.caption).fontWeight(.bold).foregroundStyle(Tema.tenue).padding(.top, 8)
            Text(campeon.uppercased()).font(Tema.titular(40)).foregroundStyle(Tema.lima).lineLimit(1).minimumScaleFactor(0.5)
            Text(torneo).font(.headline).foregroundStyle(Color.white)
            if !final.isEmpty { Text(final).font(.subheadline).foregroundStyle(Color.white) }
            if !detalle.isEmpty { Text(detalle).font(.footnote).foregroundStyle(Tema.tenue) }
            Spacer()
            Text("Armá tu torneo en One · @ucha.lab").font(.caption2).foregroundStyle(Tema.tenue)
        }
        .padding(24)
        .frame(width: 320, height: 400)
        .background(LinearGradient(colors: [Tema.panel, Tema.fondo, Tema.barra], startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(Tema.lima, lineWidth: 3))
    }

    #if !SKIP && canImport(UIKit)
    @MainActor static func guardar(_ cartel: CartelCampeon) -> URL? {
        let renderer = ImageRenderer(content: cartel.padding(30).background(Tema.barra))
        renderer.scale = 3.0
        guard let datos = renderer.uiImage?.pngData() else { return nil }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("campeon-one.png")
        try? datos.write(to: url)
        return url
    }
    #endif
}
