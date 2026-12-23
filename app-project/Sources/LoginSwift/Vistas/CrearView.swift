import SwiftUI

// Tercera pestaña: publicar un partido y manejar los propios.
struct CrearView: View {
    let abrir: (Ruta) -> Void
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

    var body: some View {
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
        .background(Tema.fondo)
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
        if !precio.isEmpty && Int(precio) == nil { return "El precio va en números, sin puntos." }
        if fecha <= Date() { return "La fecha tiene que ser futura." }
        if total == 0 { return "Elegí al menos un jugador." }
        // Si juego, mi lugar ya está ocupado.
        // En un vs, cada equipo tiene la mitad.
        let maximo = (vs ? formato.rawValue : formato.jugadores) - (miPuesto == nil ? 0 : 1)
        if total > maximo { return "Para \(formato.nombre) podés buscar hasta \(maximo) jugadores." }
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
                Text("¿Dónde se juega?").font(.headline)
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
                Text("Cuándo").font(.headline)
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
            }
            // Arranca con todo el equipo por buscar, menos yo.
            .onChange(of: miPuesto) { _, _ in completar() }
            .onChange(of: vs) { _, _ in completar() }
            .onChange(of: formato) { _, nuevo in
                // Con otro formato cambian los puestos: vuelve al del perfil.
                if !elegiPuesto || !(miPuesto.map { nuevo.posiciones.contains($0) } ?? true) {
                    miPuesto = tienda.perfil.puesto(nuevo)
                }
                // Otro formato: los contadores viejos ya no sirven.
                tocoCantidades = false
                completar()
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(vs ? "¿A quién busca cada equipo?" : "¿A quién buscás?").font(.headline)
                Text("Viene completo con todo lo que falta. Bajá los puestos que ya tengas cubiertos.")
                    .font(.footnote)
                    .foregroundStyle(Tema.tenue)
                // Un contador por cada puesto del formato.
                ForEach(formato.posiciones) { posicion in
                    contador(posicion)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Detalles (opcional)").font(.headline)
                TextField("Precio por jugador", text: $precio, prompt: Text("Precio por jugador, en pesos").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .campoNumero()
                    .enCampo()
                TextField("Nota", text: $nota, prompt: Text("Nota: \"llevar remera blanca\"").foregroundStyle(Tema.tenue))
                    .textFieldStyle(.plain)
                    .enCampo()
                // Para los que juegan siempre el mismo día.
                // Privado: no aparece en el mapa de quienes no son tus amigos.
                Toggle("Solo para mis amigos", isOn: $privado)
                    .tint(Tema.lima)
                if privado {
                    Text("Lo ven y lo pueden pedir solo tus amigos (\(tienda.amigos.count)).").font(.footnote).foregroundStyle(Tema.tenue)
                }
                Stepper(semanas == 1 ? "Solo este partido" : "Repetir \(semanas) semanas seguidas", onIncrement: { semanas = min(4, semanas + 1) }, onDecrement: { semanas = max(1, semanas - 1) })
            }
            if let pendiente {
                Text(pendiente).font(.footnote).foregroundStyle(Tema.tenue)
            }
            // Se habilita cuando no falta nada.
            BotonPrincipal(texto: "Publicar partido", activo: pendiente == nil) { publicar() }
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
        }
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

    /// Pone en los contadores todo lo que falta para el partido, si la persona no los cambió.
    private func completar() {
        guard !tocoCantidades else { return }
        cantidades = formato.faltan(equipos: vs ? 1 : 2, sinContar: miPuesto)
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
            cupos: formato.posiciones.map { Cupo(posicion: $0, cantidad: cantidades[$0] ?? 0) },
            precio: Int(precio) ?? 0, nota: nota, semanas: semanas,
            puesto: miPuesto, privado: privado,
            equipos: vs ? [equipo1, equipo2] : [String]()
        )
        guard publicado else { return }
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
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(solicitud.jugadorNombre).font(.headline)
                                Text("Quiere jugar de \(solicitud.posicion.nombre.lowercased())")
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
