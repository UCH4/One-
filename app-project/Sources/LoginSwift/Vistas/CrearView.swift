import SwiftUI

// Tercera pestaña: publicar un partido y manejar los propios.
struct CrearView: View {
    let abrir: (Ruta) -> Void

    /// Si vengo de una votación de horario, pone esa fecha y el grupo.
    private func usarBorrador() {
        guard let b = tienda.borradorCrear else { return }
        fecha = b.fecha
        grupoId = b.grupoId
        solapa = 0
        tienda.borradorCrear = nil
    }
    @Environment(Tienda.self) var tienda
    // 0 es "Nuevo" y 1 es "Mis partidos".
    @State private var solapa: Int = 0

    // Lo que se va completando en el formulario.
    @State private var formato: Formato = .cinco
    @State private var direccion: String = ""
    // Último nombre que completó la app. Sirve para no pisar el que escribió la persona.
    @State private var sugerido: String = ""
    @State private var lugar: Lugar? = nil
    // Cuenta las publicaciones, para dejar el mapa limpio después de cada una.
    @State private var publicados: Int = 0
    // Recién publicado: se ofrece mandarlo al grupo de WhatsApp.
    @State private var paraCompartir: Partido? = nil
    // Arranca mañana a esta hora.
    @State private var fecha: Date = Date().addingTimeInterval(86400.0)
    // Cuántos jugadores se buscan de cada puesto.
    @State private var cantidades: [Posicion: Int] = [:]
    // Precio por jugador, como texto para el campo. Vacío es "no dice".
    @State private var precio: String = ""
    @State private var nota: String = ""
    // Cuántas semanas seguidas se repite (1 es solo este).
    @State private var semanas: Int = 1
    // De qué juego yo en este partido. nil: no juego, solo organizo.
    @State private var miPuesto: Posicion? = nil
    // Si ya elegí a mano, no se pisa con el del perfil al cambiar de formato.
    @State private var elegiPuesto: Bool = false
    // Solo lo ven mis amigos.
    @State private var privado: Bool = false
    // Partido vs: dos equipos enlazados, con sus nombres.
    @State private var vs: Bool = false
    @State private var equipo1: String = ""
    @State private var equipo2: String = ""
    // Si cambió los contadores a mano, no se vuelven a completar solos.
    @State private var tocoCantidades: Bool = false
    // "Estoy solo yo": se busca todo el equipo menos mi puesto. Si no, todo arranca en 0.
    @State private var soloYo: Bool = false
    // Amigos que ya juegan (lugar guardado) e invitados con prioridad: id -> puesto.
    // Los que no tienen la app van como "ext:Nombre".
    @State private var yaJuegan: [String: String] = [:]
    @State private var invitados: [String: String] = [:]
    @State private var sumando: Bool = false
    // Partido de un grupo fijo ("" es para todos).
    @State private var grupoId: String = ""
    // Qué tan en serio se juega y quiénes juegan.
    @State private var nivel: Nivel = .intermedio
    @State private var tipo: TipoPartido = .abierto
    // Alias, CBU o CVU para que te paguen.
    @State private var alias: String = ""
    /// Si se paga: 0 no dice, 1 cada uno paga, 2 gratis.
    @State private var modoPago: Int = 0
    // Si alguien se baja, entra solo el primero de la lista de espera.
    @State private var esperaAutomatica: Bool = true
    // Partido fijo: cada semana se arma solo el siguiente.
    @State private var fijo: Bool = false
    // Partido fijo: cada cuántos días y cuántas veces en total (0 es sin fin).
    @State private var cadaDias: Int = 7
    @State private var vecesFijo: Int = 0
    /// Solo para grabar el reel: el puesto que se resalta mientras se suma.
    @State private var demoFoco: Posicion? = nil
    @State private var demoToque: Bool = false

    var body: some View {
        ScrollViewReader { lector in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(solapa == 0 ? "Armá un partido" : "Mis partidos").font(Tema.titular(36))
                Solapas(nombres: ["Nuevo", "Mis partidos (\(tienda.creados.count))"], elegida: $solapa)
                if solapa == 0 {
                    formulario
                } else {
                    administrar
                }
            }
            .foregroundStyle(Color.white)
            .padding(20)
        }
        #if DEBUG && !SKIP
        .task { await completarDemo(lector) }
        #endif
        }
        .background(Tema.fondo)
        .sheet(item: $paraCompartir) { partido in
            PublicadoView(partido: partido) { paraCompartir = nil }
        }
    }

    // Suma los jugadores de los puestos de este formato.
    private var total: Int { formato.posiciones.reduce(0) { $0 + (cantidades[$1] ?? 0) } }

    /// Lo que falta para poder publicar, o nil si está listo.
    private var pendiente: String? {
        if tienda.sinConexion { return "Necesitás internet para publicar un partido." }
        // Revisa en orden y muestra lo primero que falta.
        if lugar == nil { return "Falta marcar dónde se juega." }
        if direccion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Falta el nombre de la cancha." }
        if Moderacion.ofensivo(direccion + " " + nota + " " + equipo1 + " " + equipo2) { return Moderacion.aviso }
        if modoPago == 1 && precio.isEmpty { return "Poné cuánto paga cada uno." }
        if modoPago == 1 && Int(precio) == nil { return "El precio va en números, sin puntos." }
        if fecha <= Date() { return "La fecha tiene que ser futura." }
        if total == 0 && yaJuegan.isEmpty { return "Elegí al menos un jugador, o tocá \"Estoy solo yo\"." }
        // Si juego, mi lugar ya está ocupado. Los amigos que ya juegan también.
        // En un vs, cada equipo tiene la mitad.
        let maximo = (vs ? formato.rawValue : formato.jugadores) - (miPuesto == nil ? 0 : 1) - yaJuegan.count
        if total > maximo { return "Para \(formato.nombre) podés buscar hasta \(maximo) jugadores más." }
        return nil
    }

    // Formulario del partido nuevo.
    private var formulario: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Formato").font(.headline)
                HStack(spacing: 8) {
                    // Un botón por formato.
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
                Text("¿Dónde se juega?").font(.headline).id("demo-donde")
                // Buscador y mapa. exacto: pide el punto justo.
                SelectorLugar(lugar: $lugar, cerca: tienda.perfil.punto, sugerencia: "Dirección, cancha o enlace", marcador: "Cancha", exacto: true)
                    // Al cambiar el id, la vista se crea de nuevo y queda vacía.
                    .id(publicados)
                TextField("Nombre de la cancha", text: $direccion, prompt: Text("Nombre de la cancha").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
            }
            // onChange actúa cuando cambia un dato.
            .onChange(of: lugar) { _, nuevo in
                // Completa el nombre solo si la persona no escribió uno propio.
                if let nuevo, !nuevo.nombre.isEmpty, direccion.isEmpty || direccion == sugerido {
                    direccion = nuevo.nombre
                    sugerido = nuevo.nombre
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Cuándo").font(.headline).id("demo-cuando")
                // Selector de fecha y hora del sistema.
                DatePicker("Fecha y hora", selection: $fecha, displayedComponents: [.date, .hourAndMinute])
            }
            VStack(alignment: .leading, spacing: 8) {
                Toggle("Partido vs: dos equipos", isOn: $vs).tint(Tema.lima).font(.headline)
                if vs {
                    Text("Se arman dos equipos enlazados, cada uno con sus puestos y su chat. Cada uno ve la plantilla del otro. Vos jugás en el primero.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                    TextField("Tu equipo", text: $equipo1, prompt: Text("Tu equipo: \"Los Pibes\"").foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        .enCampo()
                    TextField("Rival", text: $equipo2, prompt: Text("Rival: \"Los del Barrio\"").foregroundStyle(Tema.tenue))
                        .textFieldStyle(.plain)
                        .enCampo()
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("¿De qué jugás vos?").font(.headline)
                Text("Arranca con tu puesto del perfil. Cambialo si en este partido jugás de otra cosa.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                // ScrollView horizontal: los puestos de fútbol 11 no entran en una fila.
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(formato.posiciones) { posicion in
                            chipPuesto(posicion.nombre, elegido: miPuesto == posicion) {
                                miPuesto = posicion
                                elegiPuesto = true
                            }
                        }
                        chipPuesto("No juego", elegido: miPuesto == nil) {
                            miPuesto = nil
                            elegiPuesto = true
                        }
                    }
                }
            }
            .onAppear {
                if !elegiPuesto { miPuesto = tienda.perfil.puesto(formato) }
                completar()
                usarBorrador()
            }
            .onChange(of: tienda.borradorCrear) { _, _ in usarBorrador() }
            // Arranca con todo el equipo por buscar, menos yo.
            .onChange(of: miPuesto) { _, _ in completar() }
            .onChange(of: vs) { _, _ in completar() }
            .onChange(of: soloYo) { _, _ in
                tocoCantidades = false
                completar()
            }
            .onChange(of: formato) { _, nuevo in
                // Con otro formato cambian los puestos: vuelve al del perfil.
                if !elegiPuesto || !(miPuesto.map { nuevo.posiciones.contains($0) } ?? true) {
                    miPuesto = tienda.perfil.puesto(nuevo)
                }
                // Otro formato: los contadores viejos ya no sirven.
                tocoCantidades = false
                completar()
            }
            jugadoresSumados
            VStack(alignment: .leading, spacing: 8) {
                Text(vs ? "¿A quién busca cada equipo?" : "¿A quién buscás?").font(.headline).id("demo-busco")
                Toggle("Estoy solo yo", isOn: $soloYo).tint(Tema.lima)
                Text(soloYo ? "Se busca todo el equipo menos tu puesto. Bajá lo que ya tengas cubierto." : "Sumá los puestos que te faltan, o tocá \"Estoy solo yo\" para buscar el equipo entero.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                // Un contador por cada puesto del formato.
                ForEach(formato.posiciones) { posicion in
                    contador(posicion)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Nivel").font(.headline)
                HStack(spacing: 8) {
                    ForEach(Nivel.allCases) { opcion in
                        chipPuesto(opcion.nombre, elegido: nivel == opcion) { nivel = opcion }
                    }
                }
                Text(nivel.explicacion).font(.footnote).foregroundStyle(Tema.tenue)
                Text("¿Quiénes juegan?").font(.subheadline).foregroundStyle(Tema.tenue)
                HStack(spacing: 8) {
                    ForEach(TipoPartido.allCases) { opcion in
                        chipPuesto(opcion.nombre, elegido: tipo == opcion) { tipo = opcion }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Detalles (opcional)").font(.headline)
                CampoPago(modo: $modoPago, precio: $precio, alias: $alias)
                TextField("Nota", text: $nota, prompt: Text("Nota: \"llevar remera blanca\"").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                Toggle("Lista de espera automática", isOn: $esperaAutomatica).tint(Tema.lima)
                Text(esperaAutomatica ? "Si alguien se baja, entra solo el primero que esperaba. No tenés que aceptarlo." : "Si alguien se baja, elegís vos a quién aceptar de la lista de espera.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                // Para los que juegan siempre el mismo día.
                // Privado: no aparece en el mapa de quienes no son tus amigos.
                Toggle("Solo para mis amigos", isOn: $privado)
                    .tint(Tema.lima)
                if !tienda.grupos.isEmpty {
                    Text("¿Para quién?").font(.subheadline).foregroundStyle(Tema.tenue)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            chipPuesto("Para todos", elegido: grupoId.isEmpty) { grupoId = "" }
                            ForEach(tienda.grupos, id: \.id) { grupo in
                                chipPuesto(grupo.nombre, elegido: grupoId == grupo.id) { grupoId = grupo.id }
                            }
                        }
                    }
                }
                if privado {
                    Text("Lo ven y lo pueden pedir solo tus amigos (\(tienda.amigos.count)).").font(.footnote).foregroundStyle(Tema.tenue)
                }
                // Un vs son dos partidos enlazados: no puede ser fijo.
                if !vs {
                    Toggle("Partido fijo: se repite solo", isOn: $fijo).tint(Tema.lima)
                    if fijo {
                        RepeticionFijo(cadaDias: $cadaDias, veces: $vecesFijo)
                    }
                    Text(fijo ? "Cuando termine, se arma solo el siguiente y los que jugaron tienen su lugar guardado hasta que confirman. Lo cortás cuando quieras." : "Para el de todos los martes con los de siempre.")
                        .font(.footnote)
                        .foregroundStyle(Tema.tenue)
                }
                if !fijo || vs {
                    Stepper(semanas == 1 ? "Solo este partido" : "Repetir \(semanas) semanas seguidas", onIncrement: { semanas = min(4, semanas + 1) }, onDecrement: { semanas = max(1, semanas - 1) })
                }
            }
            if let pendiente {
                Text(pendiente).font(.footnote).foregroundStyle(Tema.tenue)
            }
            // Se habilita cuando no falta nada.
            BotonPrincipal(texto: "Publicar partido", activo: pendiente == nil) { publicar() }.id("demo-publicar")
        }
    }

    // Fila con el puesto, la cantidad y los botones.
    private func contador(_ posicion: Posicion) -> some View {
        let cantidad = cantidades[posicion] ?? 0
        return HStack(spacing: 4) {
            Text(posicion.nombre)
            Spacer()
            // max evita bajar de cero.
            botonContador("-", nombre: "Quitar \(posicion.nombre.lowercased())") {
                tocoCantidades = true
                cantidades[posicion] = max(0, cantidad - 1)
            }
            Text("\(cantidad)").font(.headline).frame(width: 34)
            botonContador("+", nombre: "Agregar \(posicion.nombre.lowercased())") {
                tocoCantidades = true
                cantidades[posicion] = cantidad + 1
            }
            .scaleEffect(demoFoco == posicion && demoToque ? 0.8 : 1.0)
            .background(Circle().fill(Tema.lima.opacity(demoFoco == posicion && demoToque ? 0.6 : 0.0)))
        }
        .padding(demoFoco == posicion ? 6.0 : 0.0)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Tema.lima, lineWidth: demoFoco == posicion ? 4.0 : 0.0))
    }

    // Botón de + o -.
    private func botonContador(_ signo: String, nombre: String, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Text(signo)
                .font(.title2)
                .foregroundStyle(Color.white)
                .frame(width: 46, height: 44)
                .background(Tema.panel)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(nombre)
    }

    /// Con "Estoy solo yo" pone todo lo que falta menos mi puesto; si no, todo en 0. No pisa lo que la persona tocó.
    private func completar() {
        guard !tocoCantidades else { return }
        if soloYo {
            var faltan = formato.faltan(equipos: vs ? 1 : 2, sinContar: miPuesto)
            // Los amigos que ya juegan ocupan su puesto.
            for puesto in yaJuegan.values {
                if let posicion = Posicion(rawValue: puesto) { faltan[posicion] = max(0, (faltan[posicion] ?? 0) - 1) }
            }
            cantidades = faltan
        } else {
            cantidades = [:]
        }
    }

    // Amigos que ya juegan o invitados con prioridad.
    @ViewBuilder private var jugadoresSumados: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Amigos y conocidos").font(.headline)
            Text("Si un amigo ya juega, guardale el lugar: le llega el partido a su cuenta y lo confirma con un toque. Si lo invitás, le llega primero el aviso pero el lugar sigue abierto. Si no tiene la app, anotalo con su nombre.")
                .font(.footnote)
                .foregroundStyle(Tema.tenue)
            ForEach(yaJuegan.keys.sorted(), id: \.self) { id in
                filaSumado(id, puesto: yaJuegan[id] ?? "", detalle: id.hasPrefix("ext:") ? "Sin la app: lugar guardado" : "Ya juega: lugar guardado") {
                    yaJuegan[id] = nil
                    completar()
                }
            }
            ForEach(invitados.keys.sorted(), id: \.self) { id in
                filaSumado(id, puesto: invitados[id] ?? "", detalle: "Invitado con prioridad") { invitados[id] = nil }
            }
            BotonSecundario(texto: "Sumar amigos o conocidos") { sumando = true }
        }
        .sheet(isPresented: $sumando) {
            SumarJugadoresView(formato: formato, yaJuegan: $yaJuegan, invitados: $invitados) {
                sumando = false
                // Un invitado busca su lugar: si ese puesto estaba en 0, se abre uno.
                for puesto in invitados.values {
                    if let posicion = Posicion(rawValue: puesto) {
                        let pedidos = invitados.values.filter { $0 == puesto }.count
                        if (cantidades[posicion] ?? 0) < pedidos { cantidades[posicion] = pedidos }
                    }
                }
                completar()
            }
        }
    }

    private func filaSumado(_ id: String, puesto: String, detalle: String, quitar: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(SumarJugadoresView.nombre(id, tienda: tienda))
                Text("\(Posicion(rawValue: puesto)?.nombre ?? "") · \(detalle)").font(.footnote).foregroundStyle(Tema.tenue)
            }
            Spacer()
            Button(action: quitar) {
                Text("Quitar").font(.footnote).foregroundStyle(Tema.aviso).frame(minHeight: 40)
            }
            .buttonStyle(.plain)
        }
    }

    // Botón de un puesto: lima si está elegido.
    private func chipPuesto(_ nombre: String, elegido: Bool, accion: @escaping () -> Void) -> some View {
        Button(action: accion) {
            Text(nombre)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(elegido ? Tema.barra : Color.white)
                .padding(.horizontal, 14)
                .frame(height: 40)
                .background(elegido ? Tema.lima : Tema.panel)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .seleccionado(elegido)
    }

    #if DEBUG && !SKIP
    /// Reel "Falta 1": completa el formulario solo, despacio, y lo publica (argumento -demoFalta1).
    private func completarDemo(_ lector: ScrollViewProxy) async {
        guard ProcessInfo.processInfo.arguments.contains("-demoFalta1"), publicados == 0 else { return }
        func esperar(_ s: Double) async { try? await Task.sleep(nanoseconds: UInt64(s * 1_000_000_000)) }
        await esperar(1.2)
        withAnimation { lector.scrollTo("demo-donde", anchor: .top) }
        await esperar(0.8)
        direccion = "La Canchita"
        lugar = Lugar(nombre: "La Canchita", detalle: "Palermo", zona: "Palermo", punto: Coordenada(latitud: -34.5880, longitud: -58.4260))
        await esperar(1.6)
        withAnimation(.easeInOut(duration: 0.8)) { lector.scrollTo("demo-cuando", anchor: .top) }
        await esperar(0.6)
        fecha = Date(timeIntervalSince1970: (Date().timeIntervalSince1970 / 3600.0).rounded(.down) * 3600.0 + 2 * 3600.0)
        await esperar(1.6)
        withAnimation(.easeInOut(duration: 0.9)) { lector.scrollTo("demo-busco", anchor: .top) }
        await esperar(1.0)
        // Resalta "Arquero" y "toca" el +.
        withAnimation { demoFoco = .arquero }
        await esperar(1.4)
        withAnimation(.easeOut(duration: 0.15)) { demoToque = true }
        await esperar(0.25)
        tocoCantidades = true
        var una: [Posicion: Int] = [:]
        una[.arquero] = 1
        cantidades = una
        withAnimation(.easeOut(duration: 0.2)) { demoToque = false }
        await esperar(2.0)
        withAnimation { demoFoco = nil }
        await esperar(0.4)
        withAnimation(.easeInOut(duration: 0.9)) { lector.scrollTo("demo-publicar", anchor: .bottom) }
        await esperar(1.6)
        publicar()
        await esperar(2.6)
        paraCompartir = nil
    }
    #endif

    // Publica el partido.
    private func publicar() {
        // Vuelve a controlar, por las dudas.
        guard pendiente == nil, let lugar else { return }
        // Si no se pudo publicar, el formulario queda como estaba.
        let publicado = tienda.crear(
            formato: formato,
            // Limpia el texto y lo corta en el máximo que aceptan las reglas.
            direccion: String(direccion.trimmingCharacters(in: .whitespacesAndNewlines).prefix(100)),
            zona: String(lugar.zona.prefix(60)), lugar: lugar.punto, fecha: fecha,
            // Los lugares guardados también son cupos del partido (ya ocupados).
            cupos: formato.posiciones.map { posicion in
                Cupo(posicion: posicion, cantidad: (cantidades[posicion] ?? 0) + yaJuegan.values.filter { $0 == posicion.rawValue }.count)
            },
            precio: modoPago == 1 ? (Int(precio) ?? 0) : 0, nota: nota, semanas: semanas,
            puesto: miPuesto, privado: privado,
            equipos: vs ? [equipo1, equipo2] : [String](),
            grupoId: grupoId, reservados: yaJuegan, invitados: invitados,
            nivel: nivel, tipo: tipo, alias: modoPago == 1 ? alias : "", gratis: modoPago == 2, esperaAutomatica: esperaAutomatica, fijo: fijo && !vs,
            cadaDias: cadaDias, vecesFijo: vecesFijo
        )
        guard publicado else { return }
        paraCompartir = tienda.ultimoCreado
        // Deja el formulario vacío para el próximo.
        direccion = ""
        sugerido = ""
        self.lugar = nil
        publicados += 1
        tocoCantidades = false
        precio = ""
        nota = ""
        semanas = 1
        privado = false
        vs = false
        equipo1 = ""
        equipo2 = ""
        soloYo = false
        yaJuegan = [:]
        invitados = [:]
        grupoId = ""
        nivel = .intermedio
        tipo = .abierto
        alias = ""
        modoPago = 0
        esperaAutomatica = true
        fijo = false
        cadaDias = 7
        vecesFijo = 0
        elegiPuesto = false
        miPuesto = tienda.perfil.puesto(formato)
        completar()
        // Pasa a "Mis partidos".
        solapa = 1
    }

    // Mis partidos, cada uno con sus pedidos.
    @ViewBuilder private var administrar: some View {
        if tienda.creados.isEmpty {
            Vacio(titulo: "Todavía no creaste partidos", detalle: "Armá el primero en la solapa Nuevo.")
        } else {
            VStack(spacing: 20) {
                ForEach(tienda.creados) { partido in
                    VStack(spacing: 10) {
                        Button {
                            abrir(.detalle(partido.id))
                        } label: {
                            FilaPartido(partido: partido, titulo: partido.direccion, estado: tienda.titulo(partido))
                        }
                        .buttonStyle(.plain)
                        PedidosView(partidoId: partido.id, abrir: abrir)
                    }
                }
            }
        }
    }
}

/// Pedidos pendientes de un partido propio. Tocar uno muestra el perfil del solicitante.
struct PedidosView: View {
    let partidoId: String
    let abrir: (Ruta) -> Void
    @Environment(Tienda.self) var tienda

    var body: some View {
        VStack(spacing: 14) {
            ForEach(tienda.solicitudes(partidoId, estado: .pendiente)) { solicitud in
                VStack(alignment: .leading, spacing: 8) {
                    Button {
                        // Abre el perfil de quien pidió.
                        abrir(.solicitante(solicitud.id))
                    } label: {
                        HStack(spacing: 10) {
                            Avatar(uid: solicitud.jugadorId, nombre: solicitud.jugadorNombre, tamano: 42.0, borde: Tema.linea)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(solicitud.jugadorNombre).font(.headline)
                                Text(tienda.esSuplente(solicitud) ? "Suplente de \(solicitud.posicion.nombre.lowercased()): aceptalo si alguien se baja" : "Quiere jugar de \(solicitud.posicion.nombre.lowercased())")
                                    .font(.subheadline)
                                    .foregroundStyle(Tema.tenue)
                            }
                            Spacer()
                            Text("Ver perfil").font(.subheadline).fontWeight(.semibold).foregroundStyle(Tema.lima)
                        }
                        .foregroundStyle(Color.white)
                        .frame(minHeight: 44)
                        .tocableEntero()
                    }
                    .buttonStyle(.plain)
                    // Aceptar o rechazar.
                    RespuestaView(solicitud: solicitud)
                }
            }
        }
    }
}

/// Botones para aceptar o rechazar un pedido.
struct RespuestaView: View {
    let solicitud: Solicitud
    @Environment(Tienda.self) var tienda

    var body: some View {
        // Si ya no queda lugar, solo se puede rechazar.
        if hayLugar {
            HStack(spacing: 8) {
                BotonPrincipal(texto: "Aceptar") { tienda.responder(solicitud.id, aceptar: true) }
                BotonSecundario(texto: "Rechazar") { tienda.responder(solicitud.id, aceptar: false) }
            }
        } else {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ya no quedan lugares en esa posición.").font(.footnote).foregroundStyle(Tema.tenue)
                BotonSecundario(texto: "Rechazar") { tienda.responder(solicitud.id, aceptar: false) }
            }
        }
    }

    // Queda lugar en el puesto pedido.
    private var hayLugar: Bool {
        guard let partido = tienda.partido(solicitud.partidoId) else { return false }
        return tienda.libres(partido, solicitud.posicion) > 0
    }
}

/// Elegir puesto y sumar amigos (ya juegan o invitados) o a alguien sin la app.
struct SumarJugadoresView: View {
    let formato: Formato
    @Binding var yaJuegan: [String: String]
    @Binding var invitados: [String: String]
    let listo: () -> Void
    @Environment(Tienda.self) var tienda
    @State private var puesto: Posicion? = nil
    @State private var nombreSinApp: String = ""

    /// Nombre para mostrar: amigo, o el escrito para alguien sin la app.
    static func nombre(_ id: String, tienda: Tienda) -> String {
        id.hasPrefix("ext:") ? String(id.dropFirst(4)) : tienda.nombreAmigo(id)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("1. ¿De qué juega?").font(.headline)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(formato.posiciones) { posicion in
                                Button {
                                    puesto = posicion
                                } label: {
                                    Text(posicion.nombre)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(puesto == posicion ? Tema.barra : Color.white)
                                        .padding(.horizontal, 14)
                                        .frame(height: 40)
                                        .background(puesto == posicion ? Tema.lima : Tema.panel)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    if let puesto {
                        Text("2. ¿Quién?").font(.headline)
                        if tienda.amigos.isEmpty {
                            Text("Todavía no tenés amigos en la app. Agregalos desde tu perfil.").font(.footnote).foregroundStyle(Tema.tenue)
                        }
                        ForEach(tienda.amigos.filter { yaJuegan[$0.id] == nil && invitados[$0.id] == nil }) { amigo in
                            HStack(spacing: 8) {
                                Text(amigo.nombre)
                                Spacer()
                                Button {
                                    yaJuegan[amigo.id] = puesto.rawValue
                                } label: {
                                    Text("Ya juega").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.barra).padding(.horizontal, 12).frame(height: 36).background(Tema.lima).clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                Button {
                                    invitados[amigo.id] = puesto.rawValue
                                } label: {
                                    Text("Invitar").font(.footnote).fontWeight(.semibold).foregroundStyle(Color.white).padding(.horizontal, 12).frame(height: 36).background(Tema.panel).clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        Text("Alguien sin la app").font(.subheadline).foregroundStyle(Tema.tenue)
                        HStack(spacing: 8) {
                            TextField("Nombre", text: $nombreSinApp, prompt: Text("Nombre").foregroundStyle(Tema.tenue))
                                .textFieldStyle(.plain)
                                .enCampo()
                            Button {
                                agregarSinApp(puesto)
                            } label: {
                                Text("Anotar").font(.footnote).fontWeight(.semibold).foregroundStyle(Tema.barra).padding(.horizontal, 14).frame(height: 44).background(Tema.lima).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .foregroundStyle(Color.white)
                .padding(20)
            }
            .background(Tema.fondo, ignoresSafeAreaEdges: .all)
            .navigationTitle("Sumar jugadores")
            .tituloChico()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Listo") { listo() } }
            }
        }
    }

    private func agregarSinApp(_ puesto: Posicion) {
        // Sin puntos ni barras: el nombre va de clave en la base.
        let recortado = nombreSinApp.trimmingCharacters(in: .whitespacesAndNewlines)
        let limpio = String(recortado.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: "/", with: "").replacingOccurrences(of: "`", with: "").prefix(30))
        guard !limpio.isEmpty, !Moderacion.ofensivo(limpio), yaJuegan.count < 20 else { return }
        yaJuegan["ext:" + limpio] = puesto.rawValue
        nombreSinApp = ""
    }
}

/// Apenas se publica un partido: lo primero es mandarlo al grupo.
struct PublicadoView: View {
    @Environment(Tienda.self) private var tienda
    let partido: Partido
    let cerrar: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Icono(nombre: "checkmark.seal.fill", tamano: 44.0, color: Tema.lima)
            Text("¡Partido publicado!").font(Tema.titular(36))
            Text("Mandalo al grupo de WhatsApp. Los que no tienen One se anotan desde el link con su nombre, y vos los aceptás.")
                .foregroundStyle(Tema.tenue)
            ShareLink(item: tienda.textoParaCompartir(partido)) {
                Label("Compartir por WhatsApp", systemImage: "square.and.arrow.up")
                    .fontWeight(.semibold)
                    .foregroundStyle(Tema.fondo)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 52)
                    .background(Tema.lima)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            BotonSecundario(texto: "Ahora no") { cerrar() }
            Spacer()
        }
        .foregroundStyle(Color.white)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Tema.fondo)
    }
}

/// Cada cuánto se repite un partido fijo y cuántas veces. Se usa al crearlo y al editarlo.
struct RepeticionFijo: View {
    @Binding var cadaDias: Int
    // Cuántas veces en total, contando el primero (0 es sin fin).
    @Binding var veces: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Chips en dos filas: Cada 3 días, Todas las semanas, Cada 2 semanas, Una vez por mes.
            ForEach([[3, 7], [14, 30]], id: \.self) { fila in
                HStack(spacing: 8) {
                    ForEach(fila, id: \.self) { dias in
                        Button {
                            cadaDias = dias
                        } label: {
                            Text(Partido.nombreIntervalo(dias))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(cadaDias == dias ? Tema.barra : Color.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 40)
                                .background(cadaDias == dias ? Tema.lima : Tema.panel)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Partido.nombreIntervalo(dias))
                    }
                }
            }
            Stepper(veces == 0 ? "Sin fin, hasta que lo cortes" : "\(veces) partidos en total",
                    onIncrement: { veces = veces == 0 ? 2 : min(52, veces + 1) },
                    onDecrement: { veces = veces <= 2 ? 0 : veces - 1 })
        }
    }
}

