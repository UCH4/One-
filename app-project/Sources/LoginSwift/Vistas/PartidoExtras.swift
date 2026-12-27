import SwiftUI

// Partes del detalle del partido: ¿Venís?, lugar guardado, equipos parejos, figura y vs con otro organizador.

/// Caja con el fondo de panel, como las demás de la app.
private struct Caja<Contenido: View>: View {
    @ViewBuilder let contenido: () -> Contenido

    var body: some View {
        VStack(alignment: .leading, spacing: 10, content: contenido)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// "¿Venís?": desde 48 horas antes, a los que juegan y todavía no confirmaron.
struct ConfirmarView: View {
    let partido: Partido
    let noPuedo: () -> Void
    @Environment(Tienda.self) var tienda

    var body: some View {
        if tienda.debeConfirmar(partido) {
            Caja {
                Text("¿Venís?").font(.headline).foregroundStyle(Tema.lima)
                Text("Confirmá tu lugar: así el organizador sabe con quién cuenta.").font(.footnote).foregroundStyle(Tema.tenue)
                HStack(spacing: 8) {
                    BotonPrincipal(texto: "Voy") { tienda.confirmar(partido.id) }
                    BotonSecundario(texto: "No puedo", color: Tema.aviso, fondo: Tema.fondo) { noPuedo() }
                }
            }
        } else if tienda.puedeLlegar(partido) {
            CheckInView(partido: partido)
        } else if partido.llegaron[tienda.perfil.id] == true && partido.fecha > Date().addingTimeInterval(-7200) {
            HStack(spacing: 8) {
                Image(systemName: "location.fill").foregroundStyle(Tema.lima)
                Text("Hiciste check-in en la cancha").font(.subheadline).fontWeight(.semibold)
            }
        } else if tienda.juego(partido) && partido.confirmados[tienda.perfil.id] == true && partido.fecha > Date() {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Tema.lima)
                Text("Confirmaste que vas").font(.subheadline).fontWeight(.semibold)
            }
        }
    }
}

/// Me guardaron un lugar o me invitaron con prioridad: me sumo con un toque.
struct LugarGuardadoView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        if let puesto = tienda.lugarParaMi(partido) {
            let guardado = partido.reservados[tienda.perfil.id] != nil
            Caja {
                Text(guardado ? "\(partido.organizadorNombre) te sumó de \(puesto.nombre.lowercased())" : "\(partido.organizadorNombre) te invitó de \(puesto.nombre.lowercased())")
                    .font(.headline)
                    .foregroundStyle(Tema.lima)
                Text(guardado ? "Tu lugar está guardado. Confirmalo y queda anotado en tu perfil." : "El lugar está abierto para cualquiera: sumate antes que otro.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                BotonPrincipal(texto: "Sumarme") { tienda.sumarme(partido.id) }
            }
        }
    }
}

/// Lugares guardados para amigos que todavía no confirmaron.
struct ReservadosView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    private var puedeLiberar: Bool { tienda.esMio(partido) && !partido.cancelado && partido.fecha > Date() }

    var body: some View {
        let pendientes = partido.reservados.keys.sorted().filter { partido.aceptados[$0] == nil }
        if !pendientes.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Lugares guardados").font(.headline)
                ForEach(pendientes, id: \.self) { id in
                    HStack {
                        Text(id.hasPrefix("ext:") || tienda.esMio(partido) ? SumarJugadoresView.nombre(id, tienda: tienda) : "Amigo de \(partido.organizadorNombre)")
                        Spacer()
                        Text(Posicion(rawValue: partido.reservados[id] ?? "")?.nombre ?? "").font(.footnote).foregroundStyle(Tema.tenue)
                        // Quien organiza libera el lugar de alguien que no viene: lo puede tomar otro.
                        if puedeLiberar {
                            Button("Liberar") { tienda.liberarGuardado(partido.id, id) }
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundStyle(Tema.lima)
                                .frame(minWidth: 44, minHeight: 36)
                        }
                    }
                    .frame(minHeight: 36)
                }
                Text(puedeLiberar ? "Falta que confirmen. Si alguien no viene, liberá su lugar y lo puede tomar otro." : "Falta que confirmen. Si no tienen la app, el lugar igual queda guardado.").font(.footnote).foregroundStyle(Tema.tenue)
            }
        }
    }
}

/// Equipos parejos: quien organiza los arma; todos los ven.
struct EquiposView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        let plantel = tienda.plantel(partido)
        if !partido.esVs && plantel.count >= 2 && (tienda.esMio(partido) || !partido.equipos.isEmpty) {
            Caja {
                Text("Equipos").font(.headline)
                if partido.equipos.isEmpty {
                    Text("Repartí a los que juegan en dos equipos parejos: un arquero en cada uno, las líneas equilibradas y, si tienen calificaciones, los mejores separados.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                } else {
                    HStack(alignment: .top, spacing: 12) {
                        columna(0)
                        columna(1)
                    }
                }
                if tienda.esMio(partido) && !partido.cancelado {
                    BotonSecundario(texto: partido.equipos.isEmpty ? "Armar equipos parejos" : "Volver a armar", fondo: Tema.fondo) { tienda.armarEquipos(partido.id) }
                }
            }
            // Quien organiza: trae las notas de los que juegan para que los equipos salgan parejos.
            .task(id: plantel.count) { if tienda.esMio(partido) { await tienda.cargarNotasDelPlantel(partido.id) } }
        }
    }

    private func columna(_ numero: Int) -> some View {
        let ids = partido.equipos.filter { $0.value == numero }.map { $0.key }.sorted()
        return VStack(alignment: .leading, spacing: 4) {
            Text(EquiposParejos.nombres[numero]).font(.subheadline).fontWeight(.semibold).foregroundStyle(numero == 0 ? Tema.lima : Color.white)
            ForEach(ids, id: \.self) { id in
                VStack(alignment: .leading, spacing: 0) {
                    Text(nombre(id)).font(.footnote)
                    Text(tienda.puestoEn(partido, id)?.nombre ?? "").font(.caption2).foregroundStyle(Tema.tenue)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func nombre(_ id: String) -> String {
        tienda.jugadoresDe(partido).first(where: { $0.id == id })?.nombre ?? "Jugador"
    }
}

/// Figura del partido: después de jugar, cada uno vota al mejor.
struct FiguraView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        if partido.fecha < Date() && !partido.cancelado && tienda.plantel(partido).count >= 2 {
            Caja {
                Text("Figura del partido").font(.headline)
                if let figura = tienda.figura(partido) {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill").foregroundStyle(Tema.lima)
                        Text("\(nombre(figura)) · \(tienda.votosDe(partido.id, figura)) votos").fontWeight(.semibold)
                    }
                }
                if tienda.puedoVotar(partido) {
                    Text("¿Quién la rompió? Tu voto suma a su perfil. Podés cambiarlo hasta \(Int(Voto.dias)) días después.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    ForEach(tienda.jugadoresDe(partido).filter { $0.id != tienda.perfil.id }) { persona in
                        let elegido = tienda.miVoto(partido.id) == persona.id
                        Button {
                            tienda.votarFigura(partido.id, persona.id)
                        } label: {
                            HStack {
                                Text(persona.nombre).foregroundStyle(Color.white)
                                Spacer()
                                Image(systemName: elegido ? "star.fill" : "star").foregroundStyle(Tema.lima)
                            }
                            .frame(minHeight: 40)
                            .tocableEntero()
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(elegido ? "Votaste a \(persona.nombre)" : "Votar a \(persona.nombre)")
                    }
                } else if tienda.figura(partido) == nil {
                    Text("Todavía nadie votó.").font(.footnote).foregroundStyle(Tema.tenue)
                }
            }
            .task { await tienda.cargarVotos(partido.id) }
        }
    }

    private func nombre(_ id: String) -> String {
        tienda.jugadoresDe(partido).first(where: { $0.id == id })?.nombre ?? "Jugador"
    }
}

/// Jugar vs contra el partido de otro organizador: desafiar o aceptar un desafío.
struct DesafioView: View {
    let partido: Partido
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda
    @State private var eligiendo: Bool = false
    @State private var equipo: String = ""

    var body: some View {
        if tienda.esMio(partido) && !partido.cancelado && partido.fecha > Date() {
            let desafios = tienda.desafiosA(partido)
            if !partido.esVs || !desafios.isEmpty {
                Caja {
                    Text("Jugar vs otro partido").font(.headline)
                    ForEach(desafios) { otro in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\(otro.equipo) te desafía").fontWeight(.semibold).foregroundStyle(Tema.lima)
                            Text("\(otro.organizadorNombre) · \(otro.direccion), \(Fechas.hora(otro.fecha))").font(.footnote).foregroundStyle(Tema.tenue)
                            HStack(spacing: 8) {
                                BotonPrincipal(texto: "Aceptar") { tienda.aceptarDesafio(partido.id, de: otro.id, equipo: equipo) }
                                BotonSecundario(texto: "Ver", fondo: Tema.fondo) { abrir(.detalle(otro.id)) }
                            }
                        }
                    }
                    if !partido.esVs {
                        Text("Enlazá tu partido con el de otro organizador: cada uno arma su equipo y se ven las plantillas.")
                            .font(.footnote)
                            .foregroundStyle(Tema.tenue)
                        TextField("Nombre de tu equipo", text: $equipo, prompt: Text("Nombre de tu equipo").foregroundStyle(Tema.tenue))
                            .textFieldStyle(.plain)
                            .enCampo(fondo: Tema.fondo)
                            // En una revancha ya viene con el nombre del equipo.
                            .onAppear { if equipo.isEmpty { equipo = partido.equipo } }
                        BotonSecundario(texto: "Desafiar a otro partido", fondo: Tema.fondo) { eligiendo = true }
                    }
                }
                .sheet(isPresented: $eligiendo) { elegir }
            }
        }
    }

    private var elegir: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    let posibles = tienda.rivalesPosibles(partido)
                    if posibles.isEmpty {
                        Vacio(titulo: "No hay rivales ese día", detalle: "Se muestran los partidos de \(partido.formato.nombre) del mismo día, de otros organizadores.")
                    }
                    ForEach(posibles) { otro in
                        Button {
                            tienda.desafiar(partido.id, a: otro.id, equipo: equipo)
                            eligiendo = false
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(otro.direccion).font(.headline).foregroundStyle(Color.white)
                                Text("\(otro.organizadorNombre) · \(Fechas.hora(otro.fecha)) · \(String(format: "%.1f", otro.lugar.distancia(a: partido.lugar))) km")
                                    .font(.footnote)
                                    .foregroundStyle(Tema.tenue)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Tema.panel)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .navigationTitle("Elegí el rival")
            .tituloChico()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cerrar") { eligiendo = false } }
            }
        }
    }
}

/// Cómo salió: el organizador carga goles y comentario; los que jugaron lo validan para que nadie mienta.
struct ResultadoPartidoView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var editando: Bool = false
    @State private var golesA: Int = 0
    @State private var golesB: Int = 0
    @State private var goles: [String: Int] = [:]
    @State private var comentario: String = ""

    var body: some View {
        if partido.fecha < Date() && !partido.cancelado {
            Caja {
                Text("Resultado").font(.headline)
                if editando {
                    formulario
                } else if let cargado = tienda.resultados[partido.id] {
                    resumen(cargado)
                } else {
                    Text(tienda.puedoCargarResultado(partido) ? "Cargá cómo salió: queda en el historial de todos cuando lo validan los que jugaron." : "Todavía no se cargó.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                }
                if tienda.puedoCargarResultado(partido) && !editando {
                    BotonSecundario(texto: tienda.resultados[partido.id] == nil ? "Cargar resultado" : "Corregir", fondo: Tema.fondo) { empezar() }
                }
            }
            .task { await tienda.cargarResultado(partido.id) }
        }
    }

    /// El cartel para mandar al grupo: "5 - 3", quién ganó y los goleadores.
    private func cartelResultado(_ r: Resultado) -> CartelMes {
        let goleadores = r.goles.keys.sorted { (r.goles[$0] ?? 0) > (r.goles[$1] ?? 0) }
        var renglones = ["\(nombres[0]) \(r.golesA) - \(r.golesB) \(nombres[1])"]
        renglones.append(r.golesA == r.golesB ? "Empate" : "Ganó " + (r.golesA > r.golesB ? nombres[0] : nombres[1]))
        for id in goleadores.prefix(3) {
            let n = r.goles[id] ?? 0
            renglones.append("⚽ \(tienda.nombreEn(partido, id))" + (n > 1 ? " x\(n)" : ""))
        }
        return CartelMes(nombre: partido.direccion, numeros: renglones, companero: Fechas.dia(partido.fecha), titulo: "RESULTADO")
    }

    private var nombres: [String] {
        partido.esVs ? [partido.equipo, tienda.rival(partido)?.equipo ?? "Rival"] : EquiposParejos.nombres
    }

    @ViewBuilder private func resumen(_ cargado: ResultadoCargado) -> some View {
        let r = cargado.resultado
        HStack(spacing: 10) {
            Text(nombres[0]).fontWeight(.semibold)
            Text("\(r.golesA) - \(r.golesB)").font(Tema.titular(28)).foregroundStyle(Tema.lima)
            Text(nombres[1]).fontWeight(.semibold)
        }
        let goleadores = r.goles.keys.sorted { (r.goles[$0] ?? 0) > (r.goles[$1] ?? 0) }
        if !goleadores.isEmpty {
            Text("Goles: " + goleadores.map { "\(tienda.nombreEn(partido, $0)) \(r.goles[$0] ?? 0)" }.joined(separator: ", "))
                .font(.footnote)
        }
        if !r.comentario.isEmpty {
            Text(r.comentario).font(.footnote).foregroundStyle(Tema.tenue)
        }
        CompartirResultado(cartel: cartelResultado(r))
        HStack(spacing: 6) {
            Image(systemName: cargado.validado ? "checkmark.circle.fill" : "info.circle.fill").foregroundStyle(cargado.validado ? Tema.lima : Tema.tenue)
            Text(cargado.validado ? "Validado por los que jugaron" : "Falta que lo validen \(Resultado.validacionesNecesarias) de los que jugaron")
                .font(.footnote)
            if cargado.enContra > 0 {
                Text("· \(cargado.enContra) dicen que no").font(.footnote).foregroundStyle(Tema.aviso)
            }
        }
        if tienda.puedoValidar(partido) {
            let mia = tienda.miValidacion(partido.id)
            HStack(spacing: 8) {
                BotonPrincipal(texto: mia?.deAcuerdo == true ? "Validaste" : "Es correcto") { tienda.validar(partido.id, deAcuerdo: true) }
                BotonSecundario(texto: mia?.deAcuerdo == false ? "Dijiste que no" : "No fue así", color: Tema.aviso) { tienda.validar(partido.id, deAcuerdo: false) }
            }
        }
    }

    @ViewBuilder private var formulario: some View {
        HStack {
            marcador(nombres[0], valor: golesA, cambiar: { golesA = max(0, min(99, golesA + $0)) })
            marcador(nombres[1], valor: golesB, cambiar: { golesB = max(0, min(99, golesB + $0)) })
        }
        Text("¿Quién hizo los goles?").font(.subheadline).foregroundStyle(Tema.tenue)
        ForEach(tienda.jugadoresDe(partido)) { persona in
            let n = goles[persona.id] ?? 0
            HStack(spacing: 4) {
                Text(persona.nombre).font(.footnote)
                Spacer()
                botonMas("-") { goles[persona.id] = max(0, n - 1) }
                Text("\(n)").frame(width: 28)
                botonMas("+") { goles[persona.id] = min(30, n + 1) }
            }
        }
        TextField("Comentario", text: $comentario, prompt: Text("¿Cómo estuvo? \"Golazo de chilena\"").foregroundStyle(Tema.tenue))
            .textFieldStyle(.plain)
            .enCampo()
        Text("Si corregís un resultado ya validado, hay que validarlo de nuevo.").font(.footnote).foregroundStyle(Tema.tenue)
        HStack(spacing: 8) {
            BotonPrincipal(texto: "Guardar") {
                tienda.guardarResultado(partido.id, golesA: golesA, golesB: golesB, goles: goles, comentario: comentario)
                editando = false
            }
            BotonSecundario(texto: "Cancelar") { editando = false }
        }
    }

    private func marcador(_ nombre: String, valor: Int, cambiar: @escaping (Int) -> Void) -> some View {
        VStack(spacing: 4) {
            Text(nombre).font(.footnote).lineLimit(1)
            HStack(spacing: 4) {
                botonMas("-") { cambiar(-1) }
                Text("\(valor)").font(.title2).fontWeight(.bold).frame(width: 36)
                botonMas("+") { cambiar(1) }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func botonMas(_ signo: String, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Text(signo).foregroundStyle(Color.white).frame(width: 40, height: 40).background(Tema.fondo).clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func empezar() {
        if let r = tienda.resultados[partido.id]?.resultado {
            golesA = r.golesA
            golesB = r.golesB
            goles = r.goles
            comentario = r.comentario
        }
        editando = true
    }
}

/// Pagarle a quien organiza: cuánto, el alias para copiar y "Ya le pagué", que le avisa.
struct PagoView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    // Se copió el alias recién: el botón lo dice un rato.
    @State private var copiado: Bool = false

    var body: some View {
        if partido.precio > 0 && tienda.juego(partido) && !tienda.esMio(partido) && !partido.cancelado {
            let pago = partido.pagaron[tienda.perfil.id] == true
            Caja {
                Text(pago ? "Ya pagaste" : "Pagale $\(partido.precio) a \(partido.organizadorNombre)").font(.headline).foregroundStyle(Tema.lima)
                if !partido.alias.isEmpty && !pago {
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Alias, CBU o CVU").font(.footnote).foregroundStyle(Tema.tenue)
                            Text(partido.alias).fontWeight(.semibold).lineLimit(1)
                        }
                        Spacer()
                        Button {
                            Portapapeles.copiar(partido.alias)
                            copiado = true
                            Task { @MainActor in
                                try? await Task.sleep(nanoseconds: 2_000_000_000)
                                copiado = false
                            }
                        } label: {
                            Text(copiado ? "Copiado" : "Copiar").font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.lima).frame(minWidth: 60, minHeight: 40)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Copiar el alias")
                    }
                }
                if !pago {
                    if tienda.pagosAvisados.contains(partido.id) {
                        Text("Le avisaste que pagaste. Cuando lo vea, lo marca.").font(.footnote).foregroundStyle(Tema.tenue)
                    } else if tienda.puedoAvisarPago(partido) {
                        BotonSecundario(texto: "Ya le pagué", fondo: Tema.fondo) { tienda.avisarPago(partido.id) }
                    }
                }
            }
        }
    }
}

/// Estoy en la lista de espera de un partido lleno.
struct EsperaView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        if let pedido = tienda.miSolicitud(partido.id), pedido.estado == .pendiente, tienda.esSuplente(pedido), partido.fecha > Date(), !partido.cancelado {
            Caja {
                Text("Estás en la lista de espera").font(.headline).foregroundStyle(Tema.lima)
                Text(partido.esperaAutomatica ? "De \(pedido.posicion.nombre.lowercased()). Si alguien se baja, entrás solo, por orden de llegada, y te avisamos." : "De \(pedido.posicion.nombre.lowercased()). Si alguien se baja, el organizador te puede aceptar.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
        }
    }
}

/// Sin cuenta se puede mirar el partido; para sumarse hay que crearla.
struct SumarseSinCuentaView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @Environment(Sesion.self) var sesion

    var body: some View {
        if tienda.esVisitante && !partido.cancelado && partido.fecha > Date() {
            Caja {
                Text(tienda.lugaresLibres(partido) > 0 ? "¿Te sumás?" : "¿Querés quedar de suplente?").font(.headline).foregroundStyle(Tema.lima)
                Text("Creá tu cuenta gratis, elegí tu puesto y pedí lugar. Te traemos de vuelta a este partido.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                BotonPrincipal(texto: "Crear cuenta y sumarme") { sesion.crearCuentaDesdeVisitante(partido: partido.id) }
            }
        }
    }
}

/// "Falta gente": quien organiza les avisa a los jugadores de la zona que activaron el aviso. Una vez por partido.
struct UrgenteView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var confirmar: Bool = false

    var body: some View {
        if tienda.puedeAvisarUrgente(partido) {
            VStack(alignment: .leading, spacing: 8) {
                if tienda.yaAvisoUrgente(partido) {
                    HStack(spacing: 10) {
                        Icono(nombre: "bell.fill", tamano: 20.0, color: Tema.lima)
                        Text("Ya les avisamos a los de la zona").fontWeight(.semibold)
                    }
                    Text("Les llegó a los jugadores cerca de la cancha que tienen prendido el aviso. Se puede una vez por partido.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                } else {
                    Text("¿Te falta gente?").font(.headline)
                    Text("Avisales a los jugadores que están cerca de la cancha. Les llega a los que lo activaron, una sola vez por partido.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    BotonSecundario(texto: "Avisar a los de la zona", fondo: Tema.fondo) { confirmar = true }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .confirmationDialog("¿Avisar a los de la zona?", isPresented: $confirmar, titleVisibility: .visible) {
                Button("Avisar ahora") { tienda.avisarUrgente(partido.id) }
                Button("Volver", role: .cancel) { }
            } message: {
                Text("Les llega qué puesto falta, el día y la cancha. Se puede una sola vez por partido.")
            }
        }
    }
}

/// Alquilar jugador: en las últimas 24 horas, quien organiza ofrece plata al que venga a completar.
/// Aparte de lo que paga cada uno. One no cobra: se arreglan entre ellos, por alias, después del partido.
struct AlquilerView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var monto: String = ""
    @State private var confirmar: Bool = false

    static let naranja = Color(red: 1.0, green: 0.62, blue: 0.25)

    var body: some View {
        if tienda.esMio(partido) {
            organizador
        } else if partido.pagoJugador > 0 && !partido.cancelado {
            jugador
        }
    }

    @ViewBuilder private var organizador: some View {
        let deudas = tienda.alquiladosAceptados(partido)
        if tienda.puedeAlquilar(partido) || partido.pagoJugador > 0 || !deudas.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    Icono(nombre: "dollarsign.circle.fill", tamano: 22.0, color: AlquilerView.naranja)
                    Text("Pedir refuerzo").font(.headline)
                }
                if partido.pagoJugador > 0 {
                    Text("Ofrecés $\(partido.pagoJugador) a cada uno que venga a completar. Sus pedidos te aparecen primero, marcados como refuerzo, y los aceptás vos.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                    if tienda.puedeAlquilar(partido) {
                        Button("Dejar de ofrecer") { tienda.ofrecerPago(partido.id, monto: 0) }
                            .font(.footnote).foregroundStyle(AlquilerView.naranja)
                    }
                } else {
                    Text("¿Te falta uno de urgencia? Ofrecé plata al que venga. Se avisa a los jugadores de la zona. Los que ya están no cambian: siguen pagando lo suyo.")
                        .font(.footnote).foregroundStyle(Tema.tenue)
                    TextField("Monto", text: $monto, prompt: Text("Cuánto le pagás a cada uno, ej. 3000").foregroundStyle(Tema.tenue))
                        .padding(10).background(Tema.fondo).clipShape(RoundedRectangle(cornerRadius: 10))
                    BotonSecundario(texto: montoValido > 0 ? "Ofrecer $\(montoValido) por jugador" : "Escribí el monto", fondo: Tema.fondo) {
                        if montoValido > 0 { confirmar = true }
                    }
                }
                // A quién le debo plata.
                ForEach(deudas) { deuda in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Pagale $\(partido.pagoJugador) a \(deuda.jugadorNombre).")
                            .font(.footnote).fontWeight(.semibold).foregroundStyle(AlquilerView.naranja)
                        if deuda.aliasCobro.isEmpty {
                            Text("No cargó alias: pedíselo por el chat.").font(.caption).foregroundStyle(Tema.tenue)
                        } else {
                            Button("Copiar su alias: \(deuda.aliasCobro)") { Portapapeles.copiar(deuda.aliasCobro) }
                                .font(.caption).foregroundStyle(Tema.lima)
                        }
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .confirmationDialog("¿Ofrecer $\(montoValido) por jugador?", isPresented: $confirmar, titleVisibility: .visible) {
                Button("Ofrecer y avisar") {
                    tienda.ofrecerPago(partido.id, monto: montoValido)
                    if tienda.puedeAvisarUrgente(partido) && !tienda.yaAvisoUrgente(partido) { tienda.avisarUrgente(partido.id) }
                }
                Button("Volver", role: .cancel) { }
            } message: {
                Text("A cada jugador que aceptes como refuerzo le pagás vos $\(montoValido), por alias, después del partido. One no cobra ni maneja la plata.")
            }
        }
    }

    private var jugador: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Icono(nombre: "dollarsign.circle.fill", tamano: 22.0, color: AlquilerView.naranja)
                Text("Refuerzo: te pagan $\(partido.pagoJugador)").font(.headline).foregroundStyle(AlquilerView.naranja)
            }
            Text("Quien organiza busca un jugador de urgencia y le paga $\(partido.pagoJugador) al que venga. Tocá \"Refuerzo\" en el puesto que quieras. Te paga por alias después del partido: cargá el tuyo en Configurar → Cobrar refuerzos y se lo mandamos con tu pedido.")
                .font(.footnote).foregroundStyle(Tema.tenue)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tema.panel)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var montoValido: Int {
        let numeros = monto.filter { $0 >= "0" && $0 <= "9" }
        return min(1_000_000, Int(String(numeros.prefix(7))) ?? 0)
    }
}

/// Etiqueta naranja de alquiler, aparte de la de pago.
struct EtiquetaAlquiler: View {
    let texto: String

    var body: some View {
        Text(texto)
            .font(.caption)
            .fontWeight(.bold)
            .lineLimit(1)
            .foregroundStyle(Tema.barra)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(AlquilerView.naranja)
            .clipShape(Capsule())
    }
}

/// Los que se anotaron por el link del partido sin tener la app. Quien organiza los acepta (queda su lugar guardado) o no.
struct AnotadosWebView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda

    var body: some View {
        let lista = tienda.anotadosWeb(de: partido.id)
        if tienda.esMio(partido) && !partido.cancelado && !lista.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("Se anotaron por el link").font(.headline)
                ForEach(lista) { anotado in
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(anotado.nombre).fontWeight(.semibold)
                            Text(anotado.posicion.nombre).font(.footnote).foregroundStyle(Tema.tenue)
                        }
                        Spacer()
                        Button("No") { tienda.responderAnotado(anotado, aceptar: false) }
                            .foregroundStyle(Tema.tenue)
                            .frame(minWidth: 44, minHeight: 44)
                        Button("Aceptar") { tienda.responderAnotado(anotado, aceptar: true) }
                            .fontWeight(.semibold)
                            .foregroundStyle(Tema.lima)
                            .frame(minWidth: 44, minHeight: 44)
                    }
                }
                Text("No tienen la app: si los aceptás, su lugar queda guardado con su nombre.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Tema.panel)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
}

/// "$3000 c/u" en lima si cada uno paga, "Gratis" en blanco si nadie paga.
struct EtiquetaPago: View {
    let texto: String
    let gratis: Bool

    var body: some View {
        Text(texto)
            .font(.caption)
            .fontWeight(.bold)
            .lineLimit(1)
            .foregroundStyle(gratis ? Color.white : Tema.barra)
            .padding(.horizontal, 8)
            .frame(height: 24)
            .background(gratis ? Tema.linea : Tema.lima)
            .clipShape(Capsule())
    }
}

/// Si se paga, al crear o editar: "Cada uno paga" (con precio y alias), "Gratis" o, sin elegir, no dice nada.
struct CampoPago: View {
    /// 0 no dice, 1 cada uno paga, 2 gratis.
    @Binding var modo: Int
    @Binding var precio: String
    @Binding var alias: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("¿Se paga?").font(.subheadline).fontWeight(.semibold)
            HStack(spacing: 8) {
                // Tocar el elegido lo saca: vuelve a "no dice".
                ChipOpcion(texto: "Cada uno paga", elegido: modo == 1) { modo = modo == 1 ? 0 : 1 }
                ChipOpcion(texto: "Gratis", elegido: modo == 2) { modo = modo == 2 ? 0 : 2 }
            }
            if modo == 1 {
                TextField("Precio por jugador", text: $precio, prompt: Text("Cuánto paga cada uno, en pesos").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .campoNumero()
                    .enCampo()
                TextField("Alias", text: $alias, prompt: Text("Alias, CBU o CVU para que te paguen").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .campoMail()
                    .enCampo()
                Text("Los que juegan ven cuánto pagar y copian tu alias con un toque.").font(.footnote).foregroundStyle(Tema.tenue)
            } else if modo == 2 {
                Text("Nadie paga nada: el partido aparece como Gratis.").font(.footnote).foregroundStyle(Tema.tenue)
            }
        }
    }
}

/// "Llegué a la cancha": check-in con la ubicación, cerca de la hora del partido.
struct CheckInView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    @State private var buscando: Bool = false
    @State private var problema: String = ""

    var body: some View {
        Caja {
            Text("¿Ya llegaste?").font(.headline).foregroundStyle(Tema.lima)
            Text("Hacé check-in en la cancha: los demás ven que estás y suma a tu reputación.").font(.footnote).foregroundStyle(Tema.tenue)
            if !problema.isEmpty {
                Text(problema).font(.footnote).foregroundStyle(Tema.aviso)
            }
            BotonPrincipal(texto: buscando ? "Buscando tu ubicación..." : "Llegué a la cancha", activo: !buscando) {
                buscando = true
                problema = ""
                Task {
                    do {
                        let lugar = try await Ubicador.actual()
                        problema = tienda.llegue(partido.id, desde: lugar.punto) ?? ""
                    } catch {
                        problema = "Necesitamos tu ubicación para el check-in. Activala y probá de nuevo."
                    }
                    buscando = false
                }
            }
        }
    }
}

/// Para quien organiza, en la previa: quiénes llegaron y quiénes todavía no.
struct LlegaronView: View {
    let partido: Partido
    let abrirChat: () -> Void
    @Environment(Tienda.self) var tienda

    var body: some View {
        if let faltan = tienda.faltanLlegar(partido) {
            let total = tienda.jugadoresDe(partido).filter { $0.id != tienda.perfil.id }.count
            Caja {
                Text("Llegaron \(total - faltan.count) de \(total)").font(.headline).foregroundStyle(Tema.lima)
                if faltan.isEmpty {
                    Text("Están todos en la cancha. ¡A jugar!").font(.footnote).foregroundStyle(Tema.tenue)
                } else {
                    Text("Todavía no hicieron check-in: \(faltan.map { $0.nombre }.joined(separator: ", ")).").font(.footnote).foregroundStyle(Tema.tenue)
                    BotonSecundario(texto: "Escribirles por el chat", fondo: Tema.fondo) { abrirChat() }
                }
            }
        }
    }
}

/// Para quien organiza: quiénes todavía no pagaron y un botón para recordárselo por el chat.
struct DeudoresView: View {
    let partido: Partido
    @Environment(Tienda.self) var tienda
    // Para que el botón cambie al tocarlo.
    @State private var enviado: Bool = false

    var body: some View {
        let deben = tienda.deudores(partido)
        if tienda.esMio(partido) && !deben.isEmpty && partido.horasParaEmpezar() < 24.0 {
            let listo = enviado || tienda.yaRecordado(partido.id, "pago")
            Caja {
                Text("Falta que paguen \(deben.count)").font(.headline)
                Text(deben.map { $0.nombre }.joined(separator: ", ")).font(.footnote).foregroundStyle(Tema.tenue)
                BotonSecundario(texto: listo ? "Recordatorio enviado" : "Recordarles por el chat", fondo: Tema.fondo) {
                    tienda.recordarPago(partido)
                    enviado = true
                }
                .disabled(listo)
            }
        }
    }
}

/// Botón para mandar el resultado como imagen (al grupo, a historias). En Android se dibuja en CampeonAndroid.kt.
struct CompartirResultado: View {
    let cartel: CartelMes
    #if !SKIP && canImport(UIKit)
    @State private var imagen: URL? = nil
    #endif

    var body: some View {
        #if SKIP
        BotonSecundario(texto: "Compartir resultado", fondo: Tema.fondo) {
            compartirMesAndroid(nombre: cartel.nombre, numeros: cartel.numeros.joined(separator: "\n"), companero: cartel.companero, titulo: cartel.titulo, archivo: "resultado-one.png", aviso: "Compartir resultado")
        }
        #elseif canImport(UIKit)
        Group {
            if let imagen {
                ShareLink(item: imagen) {
                    Label("Compartir resultado", systemImage: "square.and.arrow.up").fontWeight(.semibold).foregroundStyle(Tema.lima)
                        .frame(maxWidth: .infinity).frame(minHeight: 44)
                }
            }
        }
        .task(id: cartel.numeros) { imagen = CartelMes.guardar(cartel, archivo: "resultado-one.png") }
        #endif
    }
}
